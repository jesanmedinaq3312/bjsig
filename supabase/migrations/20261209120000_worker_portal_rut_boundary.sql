-- Worker portal hardening: tenant + own-RUT boundary at the database layer.
-- This migration is intentionally local until the shared Supabase SQL is reviewed.

BEGIN;

CREATE OR REPLACE FUNCTION public.worker_portal_row_access(_tenant_id uuid, _worker_rut text)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_role text := lower(coalesce(public.current_user_role(), 'guest'));
  v_current_rut text := nullif(
    regexp_replace(upper(coalesce(public.current_worker_rut(), '')), '[.[:space:]-]', '', 'g'),
    ''
  );
  v_requested_rut text := nullif(
    regexp_replace(upper(coalesce(_worker_rut, '')), '[.[:space:]-]', '', 'g'),
    ''
  );
BEGIN
  IF auth.uid() IS NULL OR _tenant_id IS NULL
     OR _tenant_id IS DISTINCT FROM public.current_tenant_id() THEN
    RETURN false;
  END IF;

  IF public.is_platform_owner() OR v_role IN (
    'company_owner', 'admin', 'human_resources', 'manager',
    'prevencionista', 'operador', 'developer', 'superadmin'
  ) THEN
    RETURN true;
  END IF;

  IF v_role <> 'worker' OR v_requested_rut IS NULL OR v_requested_rut <> v_current_rut THEN
    RETURN false;
  END IF;

  -- A stale allowed_emails row must not keep the portal alive after termination.
  RETURN EXISTS (
    SELECT 1
    FROM public.workers AS w
    WHERE w.tenant_id = _tenant_id
      AND nullif(regexp_replace(upper(coalesce(w.rut, '')), '[.[:space:]-]', '', 'g'), '') = v_requested_rut
      AND coalesce(w.status, 'ACTIVO') <> 'INACTIVO'
      AND coalesce(w.contract_status, 'Vigente') <> 'Desvinculado'
  );
END;
$$;

REVOKE ALL ON FUNCTION public.worker_portal_row_access(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.worker_portal_row_access(uuid, text) TO authenticated;

-- workers has no worker_rut column, so the worker's requested scope is the row RUT.
DROP POLICY IF EXISTS worker_portal_workers_boundary ON public.workers;
CREATE POLICY worker_portal_workers_boundary
  ON public.workers AS RESTRICTIVE FOR SELECT TO authenticated
  USING (public.worker_portal_row_access(tenant_id, rut));

-- Every table below is read by the worker portal and must enforce the same boundary
-- independently of the filters sent by the browser.
DO $$
DECLARE
  v_table text;
BEGIN
  FOREACH v_table IN ARRAY ARRAY[
    'daily_shifts', 'qr_scan_events', 'shift_assignments', 'shift_change_logs',
    'training_attendance', 'payroll_items', 'performance_objectives',
    'performance_evaluations', 'performance_feedback', 'worker_documents',
    'epp_logs', 'incidents_ds44', 'circular_acknowledgments',
    'worker_requests', 'attendance_rectifications', 'attendance_reports'
  ] LOOP
    EXECUTE format('DROP POLICY IF EXISTS worker_portal_%s_select_boundary ON public.%I', v_table, v_table);
    EXECUTE format(
      'CREATE POLICY worker_portal_%s_select_boundary ON public.%I AS RESTRICTIVE FOR SELECT TO authenticated USING (public.worker_portal_row_access(tenant_id, worker_rut))',
      v_table, v_table
    );
  END LOOP;
END;
$$;

-- Workers cannot mutate attendance, payroll, HR, or audit rows directly. Existing
-- RPCs remain the only supported mutation path for attendance/shift workflows.
DO $$
DECLARE
  v_table text;
  v_operation text;
BEGIN
  FOREACH v_table IN ARRAY ARRAY[
    'daily_shifts', 'qr_scan_events', 'shift_assignments', 'shift_change_logs',
    'training_attendance', 'payroll_items', 'performance_objectives',
    'performance_evaluations', 'performance_feedback', 'worker_documents',
    'epp_logs', 'incidents_ds44', 'circular_acknowledgments',
    'attendance_rectifications', 'attendance_reports'
  ] LOOP
    FOREACH v_operation IN ARRAY ARRAY['insert', 'update', 'delete'] LOOP
      EXECUTE format('DROP POLICY IF EXISTS worker_portal_%s_%s_block ON public.%I', v_table, v_operation, v_table);
      IF v_operation = 'delete' THEN
        EXECUTE format(
          'CREATE POLICY worker_portal_%s_%s_block ON public.%I AS RESTRICTIVE FOR DELETE TO authenticated USING (coalesce(public.current_user_role(), ''guest'') <> ''worker'')',
          v_table, v_operation, v_table
        );
      ELSE
        EXECUTE format(
          'CREATE POLICY worker_portal_%s_%s_block ON public.%I AS RESTRICTIVE FOR %s TO authenticated WITH CHECK (coalesce(public.current_user_role(), ''guest'') <> ''worker'')',
          v_table, v_operation, v_table, upper(v_operation)
        );
      END IF;
    END LOOP;
  END LOOP;
END;
$$;

-- A worker may submit only their own request; the existing tenant policy handles
-- the rest of the operation and this restrictive policy prevents cross-RUT writes.
DROP POLICY IF EXISTS worker_portal_worker_requests_write_boundary ON public.worker_requests;
CREATE POLICY worker_portal_worker_requests_write_boundary
  ON public.worker_requests AS RESTRICTIVE FOR INSERT TO authenticated
  WITH CHECK (public.worker_portal_row_access(tenant_id, worker_rut));

COMMIT;
