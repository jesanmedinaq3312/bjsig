import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import { actorFrom, canWriteActivity } from "../_shared/authz.ts";
import { getCorsHeaders, isOriginAllowed } from "../_shared/auth.ts";
import { checkGpsSessionAccess } from "../_shared/gps-gate.ts";
import { checkAndRecordEdgeRateLimit } from "../_shared/rate-limit.ts";
import { parseNavigationEvent } from "./_shared/activity.ts";

function json(request: Request, body: unknown, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...getCorsHeaders(request), "Content-Type": "application/json" },
  });
}

function safeUuid(value: unknown): string | null {
  return typeof value === "string" &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(value)
    ? value
    : null;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: getCorsHeaders(request) });
  }
  if (!isOriginAllowed(request)) return json(request, { error: "ORIGIN_NOT_ALLOWED" }, 403);
  if (request.method !== "POST") return json(request, { error: "METHOD_NOT_ALLOWED" }, 405);

  try {
    const authHeader = request.headers.get("Authorization");
    if (!authHeader?.startsWith("Bearer "))
      return json(request, { error: "Sesión requerida." }, 401);
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !anonKey || !serviceKey) {
      return json(request, { error: "Configuración server-side incompleta." }, 503);
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const [{ data: userData, error: userError }, { data: claimsData, error: claimsError }] =
      await Promise.all([
        userClient.auth.getUser(),
        userClient.auth.getClaims(authHeader.slice("Bearer ".length)),
      ]);
    if (userError || claimsError || !userData.user)
      return json(request, { error: "Sesión inválida." }, 401);
    const aal = typeof claimsData?.claims?.aal === "string" ? claimsData.claims.aal : null;
    const gpsAccess = await checkGpsSessionAccess(userClient);
    if (!gpsAccess.allowed) {
      return json(
        request,
        { error: gpsAccess.code },
        gpsAccess.code === "GPS_REQUIRED" ? 403 : 503,
      );
    }

    const payload: unknown = await request.json();
    const event = parseNavigationEvent(payload);
    if (!event) return json(request, { error: "INVALID_ACTIVITY_EVENT" }, 400);

    const [{ data: role }, { data: tenant }, { data: owner }, { data: superadmin }] =
      await Promise.all([
        userClient.rpc("current_user_role"),
        userClient.rpc("current_tenant_id"),
        userClient.rpc("is_platform_owner"),
        userClient.rpc("is_superadmin"),
      ]);
    const email = userData.user.email?.trim().toLowerCase();
    if (!email) return json(request, { error: "Sesión inválida." }, 401);
    const tenantId = safeUuid(tenant);
    let devTenantIds: string[] = [];
    const admin = createClient(supabaseUrl, serviceKey);
    if (owner === true && superadmin !== true) {
      const { data: memberships, error } = await admin
        .from("tenant_memberships")
        .select("tenant_id")
        .eq("user_email", email)
        .eq("role", "developer")
        .eq("active", true);
      if (error) return json(request, { error: "TENANT_SCOPE_UNAVAILABLE" }, 503);
      devTenantIds = (memberships ?? []).map((row: { tenant_id: string }) => row.tenant_id);
    }
    const actor = actorFrom({
      superadmin: superadmin === true,
      platformOwner: owner === true,
      role: String(role ?? ""),
      email,
      tenantId,
      devTenantIds,
    });
    const rawPayload = payload as Record<string, unknown>;
    const decision = canWriteActivity(actor, rawPayload.tenant_id ?? tenantId, true, aal);
    if (!decision.ok) return json(request, { error: decision.code }, decision.status);
    const authorizedTenant = decision.tenantId;

    const ip = request.headers.get("cf-connecting-ip")?.trim() || "unknown";
    const [ipLimit, userLimit] = await Promise.all([
      checkAndRecordEdgeRateLimit(admin, `activity-ip:${ip}`, 120, 60),
      checkAndRecordEdgeRateLimit(admin, `activity-user:${userData.user.id}:${ip}`, 60, 60),
    ]);
    if (ipLimit === "unavailable" || userLimit === "unavailable") {
      return json(request, { error: "RATE_LIMIT_UNAVAILABLE" }, 503);
    }
    if (ipLimit === "limited" || userLimit === "limited") {
      return json(request, { error: "RATE_LIMITED" }, 429);
    }

    const { data: policyResult, error: policyError } = await admin.rpc("evaluate_saas_ip_access", {
      _tenant_id: authorizedTenant,
      _ip: ip === "unknown" ? null : ip,
    });
    if (policyError) return json(request, { error: "IP_POLICY_UNAVAILABLE" }, 503);
    const policy = Array.isArray(policyResult) ? policyResult[0] : policyResult;
    if (!policy?.allowed) {
      await admin.from("saas_data_audit_events").insert({
        tenant_id: authorizedTenant,
        actor_user_id: userData.user.id,
        action: "activity_log.denied_by_ip",
        resource_type: "activity_logs",
        classification: "security",
        outcome: "denied",
        ip_address: ip === "unknown" ? null : ip,
        user_agent: request.headers.get("user-agent")?.slice(0, 256) ?? null,
        metadata: { decision: policy?.decision ?? "deny", reason: policy?.reason ?? null },
      });
      return json(request, { error: "IP_NOT_ALLOWED" }, 403);
    }

    const { error: insertError } = await admin.from("activity_logs").insert({
      tenant_id: authorizedTenant,
      user_email: email,
      action: event.action,
      entity: "navigation",
      entity_id: null,
      entity_label: event.pagePath,
      details: {
        event: event.action,
        ...(event.durationSeconds !== null ? { duration_seconds: event.durationSeconds } : {}),
        ...(event.reason ? { reason: event.reason } : {}),
      },
      ip_hint: ip === "unknown" ? null : ip,
      user_agent: request.headers.get("user-agent")?.slice(0, 256) ?? null,
      user_role: String(role ?? (owner === true ? "platform_owner" : "tenant_user")).slice(0, 80),
      session_id: safeUuid(claimsData?.claims?.session_id),
      page_path: event.pagePath,
      session_duration: event.durationSeconds,
    });
    if (insertError) return json(request, { error: "No se pudo persistir el log." }, 500);
    return json(request, { ok: true, decision: policy.decision }, 200);
  } catch {
    return json(request, { error: "No se pudo registrar actividad." }, 500);
  }
});
