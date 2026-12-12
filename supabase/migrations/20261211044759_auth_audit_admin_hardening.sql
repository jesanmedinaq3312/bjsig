BEGIN;

-- Fail closed if canonicalization would merge existing identities. Never delete or
-- merge colliding authorization records automatically.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.allowed_emails
    GROUP BY lower(trim(email))
    HAVING count(*) > 1
  ) THEN
    RAISE EXCEPTION 'allowed_emails contains case/whitespace-colliding email identities; resolve them manually before this migration';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.tenant_memberships
    GROUP BY tenant_id, lower(trim(user_email))
    HAVING count(*) > 1
  ) THEN
    RAISE EXCEPTION 'tenant_memberships contains case/whitespace-colliding identities; resolve them manually before this migration';
  END IF;
END;
$$;

UPDATE public.allowed_emails
SET email = lower(trim(email))
WHERE email <> lower(trim(email));

UPDATE public.tenant_memberships
SET user_email = lower(trim(user_email))
WHERE user_email <> lower(trim(user_email));

ALTER TABLE public.allowed_emails
  ADD CONSTRAINT allowed_emails_email_normalized_check
  CHECK (email = lower(trim(email)));

ALTER TABLE public.tenant_memberships
  ADD CONSTRAINT tenant_memberships_user_email_normalized_check
  CHECK (user_email = lower(trim(user_email)));

-- Targeted service-role lookup replaces O(n) Auth Admin listUsers scans.
CREATE OR REPLACE FUNCTION public.find_auth_user_by_email(p_email text)
RETURNS TABLE(id uuid, email text, created_at timestamptz)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, auth
AS $$
DECLARE
  v_email text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
  v_matches integer;
BEGIN
  IF v_email = '' OR pg_catalog.length(v_email) > 254 THEN
    RETURN;
  END IF;

  SELECT count(*)::integer
  INTO v_matches
  FROM auth.users AS u
  WHERE pg_catalog.lower(u.email) = v_email;

  IF v_matches > 1 THEN
    RAISE EXCEPTION 'AUTH_EMAIL_AMBIGUOUS' USING ERRCODE = '22000';
  END IF;

  RETURN QUERY
  SELECT u.id, u.email, u.created_at
  FROM auth.users AS u
  WHERE pg_catalog.lower(u.email) = v_email
  LIMIT 1;
END;
$$;

REVOKE ALL ON FUNCTION public.find_auth_user_by_email(text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.find_auth_user_by_email(text) TO service_role;

-- Small, hashed buckets give public login-failure reporting and authenticated
-- navigation audit a shared atomic limiter without retaining raw emails or IPs.
CREATE TABLE public.edge_rate_limit_buckets (
  bucket_key text PRIMARY KEY,
  window_started_at timestamptz NOT NULL,
  request_count integer NOT NULL,
  updated_at timestamptz NOT NULL
);
CREATE INDEX edge_rate_limit_buckets_updated_at_idx
  ON public.edge_rate_limit_buckets (updated_at);
ALTER TABLE public.edge_rate_limit_buckets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.edge_rate_limit_buckets FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.check_edge_rate_limit(
  p_bucket_key text,
  p_max_attempts integer,
  p_window_seconds integer
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
  v_now timestamptz := pg_catalog.now();
  v_cutoff timestamptz;
  v_count integer;
BEGIN
  IF p_bucket_key IS NULL
     OR p_bucket_key !~ '^[a-f0-9]{64}$'
     OR p_max_attempts < 1 OR p_max_attempts > 100000
     OR p_window_seconds < 1 OR p_window_seconds > 86400 THEN
    RETURN false;
  END IF;

  v_cutoff := v_now - pg_catalog.make_interval(secs => p_window_seconds);
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_bucket_key, 0));
  DELETE FROM public.edge_rate_limit_buckets
  WHERE updated_at < v_now - interval '1 day';

  INSERT INTO public.edge_rate_limit_buckets AS bucket
    (bucket_key, window_started_at, request_count, updated_at)
  VALUES (p_bucket_key, v_now, 1, v_now)
  ON CONFLICT (bucket_key) DO UPDATE
  SET window_started_at = CASE
        WHEN bucket.window_started_at <= v_cutoff THEN v_now
        ELSE bucket.window_started_at
      END,
      request_count = CASE
        WHEN bucket.window_started_at <= v_cutoff THEN 1
        ELSE pg_catalog.least(bucket.request_count + 1, p_max_attempts + 1)
      END,
      updated_at = v_now
  RETURNING request_count INTO v_count;

  RETURN v_count <= p_max_attempts;
END;
$$;

REVOKE ALL ON FUNCTION public.check_edge_rate_limit(text, integer, integer) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.check_edge_rate_limit(text, integer, integer) TO service_role;

CREATE OR REPLACE FUNCTION public.provision_tenant_access(
  _tenant_id uuid,
  _email text,
  _role text,
  _permissions jsonb DEFAULT '{}'::jsonb
)
RETURNS public.allowed_emails
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, pg_temp
AS $$
DECLARE
  result public.allowed_emails;
  clean_email text := lower(trim(_email));
  requested_role text := lower(trim(_role));
  requested_permissions jsonb := coalesce(_permissions, '{}'::jsonb);
  actor_role text := lower(coalesce(public.current_user_role(), 'guest'));
  actor_email text := lower(trim(coalesce(public.current_user_email(), '')));
  actor_rank integer := -1;
  target_rank integer := -1;
  is_superadmin boolean := public.is_superadmin();
  is_platform boolean := public.is_platform_owner();
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501'; END IF;
  IF _tenant_id IS NULL THEN RAISE EXCEPTION 'TENANT_REQUIRED'; END IF;
  IF clean_email = '' THEN RAISE EXCEPTION 'EMAIL_REQUIRED'; END IF;
  IF requested_role NOT IN ('company_owner','human_resources','admin','manager','prevencionista','operador') THEN
    RAISE EXCEPTION 'ROLE_NOT_ALLOWED';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.tenants t WHERE t.id = _tenant_id AND coalesce(t.active, false)) THEN
    RAISE EXCEPTION 'TENANT_NOT_ACTIVE';
  END IF;

  IF actor_email = '' THEN RAISE EXCEPTION 'ACTOR_EMAIL_REQUIRED' USING ERRCODE = '42501'; END IF;
  IF is_superadmin THEN
    actor_rank := 110;
  ELSIF is_platform THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.tenant_memberships m
      WHERE lower(m.user_email) = actor_email AND m.tenant_id = _tenant_id
        AND m.role = 'developer' AND m.active
      UNION ALL
      SELECT 1 FROM public.allowed_emails a
      WHERE lower(a.email) = actor_email AND a.tenant_id = _tenant_id
        AND a.role = 'developer' AND a.active
    ) THEN RAISE EXCEPTION 'TENANT_ACCESS_DENIED' USING ERRCODE = '42501'; END IF;
    actor_role := 'developer';
    actor_rank := 100;
  ELSE
    IF actor_role NOT IN ('company_owner', 'admin') THEN RAISE EXCEPTION 'USER_MANAGEMENT_NOT_ALLOWED' USING ERRCODE = '42501'; END IF;
    IF requested_role NOT IN ('human_resources', 'operador', 'prevencionista') THEN
      RAISE EXCEPTION 'ROLE_ESCALATION_NOT_ALLOWED' USING ERRCODE = '42501';
    END IF;
    IF public.current_tenant_id() IS DISTINCT FROM _tenant_id THEN RAISE EXCEPTION 'TENANT_CONTEXT_REQUIRED' USING ERRCODE = '42501'; END IF;
    IF NOT EXISTS (
      SELECT 1 FROM public.allowed_emails a
      WHERE lower(a.email) = actor_email AND a.tenant_id = _tenant_id
        AND a.active AND a.role = actor_role
    ) THEN RAISE EXCEPTION 'TENANT_ACCESS_DENIED' USING ERRCODE = '42501'; END IF;
    actor_rank := CASE actor_role WHEN 'company_owner' THEN 50 WHEN 'admin' THEN 40 ELSE -1 END;
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.allowed_emails a
    WHERE lower(a.email) = clean_email
      AND (a.tenant_id IS NULL OR a.role IN ('developer', 'superadmin'))
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
    WHERE lower(m.user_email) = clean_email AND m.role IN ('developer', 'superadmin')
  ) THEN RAISE EXCEPTION 'PLATFORM_ACCOUNT_PROTECTED' USING ERRCODE = '42501'; END IF;

  IF EXISTS (
    SELECT 1 FROM public.allowed_emails a
    WHERE lower(a.email) = clean_email AND a.tenant_id IS NOT NULL AND a.tenant_id <> _tenant_id
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
    WHERE lower(m.user_email) = clean_email AND m.tenant_id <> _tenant_id AND m.active
  ) THEN RAISE EXCEPTION 'EMAIL_ASSIGNED_TO_OTHER_TENANT' USING ERRCODE = '42501'; END IF;

  SELECT coalesce(max(CASE lower(r.role)
    WHEN 'superadmin' THEN 110 WHEN 'developer' THEN 100 WHEN 'company_owner' THEN 50
    WHEN 'admin' THEN 40 WHEN 'human_resources' THEN 30
    WHEN 'manager' THEN 10 WHEN 'prevencionista' THEN 10 WHEN 'operador' THEN 10
    WHEN 'worker' THEN 0 ELSE 1000 END), -1)
  INTO target_rank
  FROM (
    SELECT a.role FROM public.allowed_emails a WHERE lower(a.email) = clean_email AND a.tenant_id = _tenant_id
    UNION ALL
    SELECT m.role FROM public.tenant_memberships m WHERE lower(m.user_email) = clean_email AND m.tenant_id = _tenant_id
  ) AS r;

  IF requested_role = 'company_owner' THEN
    IF 50 >= actor_rank AND NOT is_platform THEN RAISE EXCEPTION 'ROLE_ESCALATION_NOT_ALLOWED' USING ERRCODE = '42501'; END IF;
  ELSIF (CASE requested_role WHEN 'admin' THEN 40 WHEN 'human_resources' THEN 30 WHEN 'manager' THEN 10 WHEN 'prevencionista' THEN 10 WHEN 'operador' THEN 10 ELSE 1000 END) >= actor_rank THEN
    RAISE EXCEPTION 'ROLE_ESCALATION_NOT_ALLOWED' USING ERRCODE = '42501';
  END IF;

  IF NOT is_platform AND target_rank >= actor_rank THEN
    RAISE EXCEPTION 'TARGET_ROLE_NOT_LOWER' USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.allowed_emails(email, role, active, permissions, tenant_id)
  VALUES(clean_email, requested_role, true, requested_permissions, _tenant_id)
  ON CONFLICT(email) DO UPDATE
    SET role = excluded.role, active = true, permissions = excluded.permissions, tenant_id = excluded.tenant_id
  RETURNING * INTO result;

  INSERT INTO public.tenant_memberships(tenant_id, user_email, role, active, permissions)
  VALUES(_tenant_id, clean_email, requested_role, true, requested_permissions)
  ON CONFLICT(user_email, tenant_id) DO UPDATE
    SET role = excluded.role, active = true, permissions = excluded.permissions;

  RETURN result;
END;
$$;

CREATE OR REPLACE FUNCTION public.provision_worker_access(
  _tenant_id uuid,
  _email text,
  _worker_rut text,
  _permissions jsonb DEFAULT '{}'::jsonb
)
RETURNS public.allowed_emails
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, pg_temp
AS $$
DECLARE
  result public.allowed_emails;
  clean_email text := lower(trim(_email));
  clean_worker_rut text := upper(regexp_replace(trim(coalesce(_worker_rut, '')), '[.[:space:]-]', '', 'g'));
  actor_role text := lower(coalesce(public.current_user_role(), 'guest'));
  actor_email text := lower(trim(coalesce(public.current_user_email(), '')));
  actor_rank integer := -1;
  target_rank integer := -1;
  is_superadmin boolean := public.is_superadmin();
  is_platform boolean := public.is_platform_owner();
  existing_auth boolean := false;
  next_must_change boolean := true;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501'; END IF;
  IF _tenant_id IS NULL OR clean_email = '' OR trim(coalesce(_worker_rut, '')) = '' THEN
    RAISE EXCEPTION 'WORKER_ACCESS_DATA_REQUIRED';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.tenants t WHERE t.id = _tenant_id AND coalesce(t.active, false)) THEN
    RAISE EXCEPTION 'TENANT_NOT_ACTIVE';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.workers w
    WHERE w.tenant_id = _tenant_id
      AND upper(regexp_replace(w.rut, '[.[:space:]-]', '', 'g')) = clean_worker_rut
  ) THEN
    RAISE EXCEPTION 'WORKER_NOT_IN_TENANT' USING ERRCODE = '42501';
  END IF;
  IF actor_email = '' THEN RAISE EXCEPTION 'ACTOR_EMAIL_REQUIRED' USING ERRCODE = '42501'; END IF;

  IF is_superadmin THEN
    actor_rank := 110;
  ELSIF is_platform THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.tenant_memberships m
      WHERE lower(m.user_email) = actor_email AND m.tenant_id = _tenant_id
        AND m.role = 'developer' AND m.active
      UNION ALL
      SELECT 1 FROM public.allowed_emails a
      WHERE lower(a.email) = actor_email AND a.tenant_id = _tenant_id
        AND a.role = 'developer' AND a.active
    ) THEN RAISE EXCEPTION 'TENANT_ACCESS_DENIED' USING ERRCODE = '42501'; END IF;
    actor_role := 'developer';
    actor_rank := 100;
  ELSE
    IF actor_role NOT IN ('company_owner', 'admin', 'human_resources') THEN
      RAISE EXCEPTION 'WORKER_MANAGEMENT_NOT_ALLOWED' USING ERRCODE = '42501';
    END IF;
    IF public.current_tenant_id() IS DISTINCT FROM _tenant_id THEN RAISE EXCEPTION 'TENANT_CONTEXT_REQUIRED' USING ERRCODE = '42501'; END IF;
    IF NOT EXISTS (
      SELECT 1 FROM public.allowed_emails a
      WHERE lower(a.email) = actor_email AND a.tenant_id = _tenant_id
        AND a.active AND a.role = actor_role
    ) THEN RAISE EXCEPTION 'TENANT_ACCESS_DENIED' USING ERRCODE = '42501'; END IF;
    actor_rank := CASE actor_role WHEN 'company_owner' THEN 50 WHEN 'admin' THEN 40 WHEN 'human_resources' THEN 30 ELSE -1 END;
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.allowed_emails a
    WHERE lower(a.email) = clean_email
      AND (a.tenant_id IS NULL OR a.role IN ('developer', 'superadmin'))
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
    WHERE lower(m.user_email) = clean_email AND m.role IN ('developer', 'superadmin')
  ) THEN RAISE EXCEPTION 'PLATFORM_ACCOUNT_PROTECTED' USING ERRCODE = '42501'; END IF;

  IF EXISTS (
    SELECT 1 FROM public.allowed_emails a
    WHERE lower(a.email) = clean_email AND a.tenant_id IS NOT NULL AND a.tenant_id <> _tenant_id
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
    WHERE lower(m.user_email) = clean_email AND m.tenant_id <> _tenant_id AND m.active
  ) THEN RAISE EXCEPTION 'EMAIL_ASSIGNED_TO_OTHER_TENANT' USING ERRCODE = '42501'; END IF;

  SELECT coalesce(max(CASE lower(r.role)
    WHEN 'superadmin' THEN 110 WHEN 'developer' THEN 100 WHEN 'company_owner' THEN 50
    WHEN 'admin' THEN 40 WHEN 'human_resources' THEN 30
    WHEN 'manager' THEN 10 WHEN 'prevencionista' THEN 10 WHEN 'operador' THEN 10
    WHEN 'worker' THEN 0 ELSE 1000 END), -1)
  INTO target_rank
  FROM (
    SELECT a.role FROM public.allowed_emails a WHERE lower(a.email) = clean_email AND a.tenant_id = _tenant_id
    UNION ALL
    SELECT m.role FROM public.tenant_memberships m WHERE lower(m.user_email) = clean_email AND m.tenant_id = _tenant_id
  ) AS r;

  IF NOT is_platform AND target_rank >= actor_rank THEN
    RAISE EXCEPTION 'TARGET_ROLE_NOT_LOWER' USING ERRCODE = '42501';
  END IF;

  SELECT EXISTS (SELECT 1 FROM auth.users u WHERE lower(u.email) = clean_email)
  INTO existing_auth;
  IF existing_auth THEN
    SELECT coalesce(a.must_change_password, false)
    INTO next_must_change
    FROM public.allowed_emails a
    WHERE lower(a.email) = clean_email;
    IF NOT FOUND THEN next_must_change := false; END IF;
  ELSE
    next_must_change := true;
  END IF;

  INSERT INTO public.allowed_emails(email, role, active, permissions, tenant_id, worker_rut, must_change_password, ad_synced)
  VALUES(clean_email, 'worker', true, coalesce(_permissions, '{}'::jsonb), _tenant_id, trim(_worker_rut), next_must_change, coalesce((_permissions->>'ad_synced')::boolean, false))
  ON CONFLICT(email) DO UPDATE
    SET role = 'worker', active = true, permissions = excluded.permissions,
        tenant_id = excluded.tenant_id, worker_rut = excluded.worker_rut,
        must_change_password = next_must_change, ad_synced = excluded.ad_synced
  RETURNING * INTO result;

  INSERT INTO public.tenant_memberships(tenant_id, user_email, role, active, permissions)
  VALUES(_tenant_id, clean_email, 'worker', true, coalesce(_permissions, '{}'::jsonb))
  ON CONFLICT(user_email, tenant_id) DO UPDATE
    SET role = 'worker', active = true, permissions = excluded.permissions;

  RETURN result;
END;
$$;

-- Preserve authenticated callers. Authorization now happens inside each SECURITY
-- DEFINER function; do not rely on the Edge Function as the only boundary.
REVOKE ALL ON FUNCTION public.provision_tenant_access(uuid, text, text, jsonb) FROM PUBLIC, anon, service_role;
REVOKE ALL ON FUNCTION public.provision_worker_access(uuid, text, text, jsonb) FROM PUBLIC, anon, service_role;
GRANT EXECUTE ON FUNCTION public.provision_tenant_access(uuid, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.provision_worker_access(uuid, text, text, jsonb) TO authenticated;

COMMIT;
