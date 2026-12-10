import { useCallback, useEffect, useState } from "react";
import type { OnboardingForm } from "@/components/saas/OnboardingWelcomeModal";
import { authorizationErrorMessage } from "@/lib/authorization";
import { supabase } from "@/lib/supabase";
import type {
  CarteraForm,
  OperationalEvent,
  Plan,
  SaasBillingNotice,
  SaasInternalNotification,
  SaasOnboardingDelivery,
  SaasOnboardingProfile,
  SaasTenantContract,
  TenantBranding,
  TenantOverview,
  TenantStorageUsage,
} from "../types";
import { FALLBACK_PLANS, normalizeFeatureKeys } from "../lib/formatters";
import {
  BILLING_NOTICE_COLUMNS,
  CARTERA_COLUMNS,
  CONTRACT_COLUMNS,
  NOTIFICATION_COLUMNS,
  ONBOARDING_DELIVERY_COLUMNS,
  ONBOARDING_PROFILE_COLUMNS,
} from "../lib/queryColumns";

export function useSaasControlData() {
  const [showTrash, setShowTrash] = useState(false);
  const [tenants, setTenants] = useState<TenantOverview[]>([]);
  const [plans, setPlans] = useState<Plan[]>([]);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [overrides, setOverrides] = useState<Record<string, boolean>>({});
  const [events, setEvents] = useState<OperationalEvent[]>([]);
  const [storageUsage, setStorageUsage] = useState<TenantStorageUsage[]>([]);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [lastRefresh, setLastRefresh] = useState<Date | null>(null);
  const [showLandingPreview, setShowLandingPreview] = useState(false);
  const [activeSection, setActiveSection] = useState<
    | "overview"
    | "containers"
    | "settings"
    | "monitoring"
    | "audit"
    | "portal"
    | "captadores"
    | "devteam"
    | "cartera"
    | "branding"
    | "landing"
    | "main-landing"
    | "backup"
    | "governance"
  >("overview");
  const [enteringTenantId, setEnteringTenantId] = useState<string | null>(null);
  const [captadores, setCaptadores] = useState<
    Array<{
      id: string;
      full_name: string;
      email: string;
      active: boolean;
      demo_tenant_id: string | null;
    }>
  >([]);
  const [devOperators, setDevOperators] = useState<
    Array<{
      id: string;
      email: string;
      active: boolean;
      permissions: Record<string, boolean | string[]>;
      tenant_ids: string[];
    }>
  >([]);
  const [devTeamForm, setDevTeamForm] = useState<{
    id?: string;
    email: string;
    password: string;
    active: boolean;
    permissions: Record<string, boolean | string[]>;
    tenant_ids: string[];
  } | null>(null);
  const [cartera, setCartera] = useState<
    Array<{
      id: string;
      tenant_id: string;
      payment_status: string;
      next_payment_date: string | null;
      monthly_amount: number | null;
      iva_amount: number | null;
      notes: string | null;
      company_rut: string | null;
      legal_representative_name: string | null;
      legal_representative_rut: string | null;
      billing_email: string | null;
      billing_phone: string | null;
      billing_address: string | null;
      payment_day: number | null;
    }>
  >([]);
  const [billingNotices, setBillingNotices] = useState<SaasBillingNotice[]>([]);
  const [onboardingProfiles, setOnboardingProfiles] = useState<SaasOnboardingProfile[]>([]);
  const [onboardingDeliveries, setOnboardingDeliveries] = useState<SaasOnboardingDelivery[]>([]);
  const [internalNotifications, setInternalNotifications] = useState<SaasInternalNotification[]>(
    [],
  );
  const [contracts, setContracts] = useState<SaasTenantContract[]>([]);
  const [carteraForm, setCarteraForm] = useState<CarteraForm | null>(null);
  const [contractForm, setContractForm] = useState<{
    id?: string;
    tenant_id: string;
    title: string;
    contract_url: string;
    status: string;
    counterparty_name: string;
    counterparty_rut: string;
    signed_at: string;
    expires_at: string;
    notes: string;
  } | null>(null);
  const [eventTenant, setEventTenant] = useState("all");
  const [eventType, setEventType] = useState("all");
  const [eventSearch, setEventSearch] = useState("");
  const [branding, setBranding] = useState<TenantBranding[]>([]);
  const [brandingTenantId, setBrandingTenantId] = useState<string | null>(null);
  const [brandingSaving, setBrandingSaving] = useState(false);
  const [expandedPortalTenants, setExpandedPortalTenants] = useState<Set<string>>(new Set());
  const [portalWorkers, setPortalWorkers] = useState<
    Record<
      string,
      Array<{
        id: string;
        rut: string;
        full_name: string;
        email: string | null;
        position: string | null;
      }>
    >
  >({});
  const [portalWorkerErrors, setPortalWorkerErrors] = useState<Record<string, string>>({});
  const [portalLoadingTenantId, setPortalLoadingTenantId] = useState<string | null>(null);
  const [portalPreview, setPortalPreview] = useState<{
    tenant: TenantOverview;
    worker: { rut: string; full_name: string; email: string | null };
  } | null>(null);
  const [portalWorkerSearch, setPortalWorkerSearch] = useState("");
  const [backupLoading, setBackupLoading] = useState<string | null>(null);
  const [cloneSource, setCloneSource] = useState<TenantOverview | null>(null);
  const [cloneDraft, setCloneDraft] = useState({ name: "", slug: "", ownerEmail: "" });
  const [cloneRoleTemplates, setCloneRoleTemplates] = useState(true);
  const [detailTenantId, setDetailTenantId] = useState<string | null>(null);
  const [notificationForm, setNotificationForm] = useState<{
    tenant_id: string;
    template_key: string;
    title: string;
    priority: string;
    message: string;
  } | null>(null);
  const [communicationTenantId, setCommunicationTenantId] = useState("");
  const [onboardingForm, setOnboardingForm] = useState<OnboardingForm | null>(null);
  const [dashboardTenantQuery, setDashboardTenantQuery] = useState("");
  const [dashboardHealthFilter, setDashboardHealthFilter] = useState<
    "all" | "healthy" | "attention"
  >("all");

  const load = useCallback(async () => {
    setLoading(true);
    setMessage(null);
    try {
      // Refresh the server-side logical usage snapshot before reading it. The
      // physical Supabase quota remains project-wide; this is an allocation
      // signal used to compare companies and future application plans.
      const { error: usageRefreshError } = await supabase.rpc("refresh_tenant_usage_daily", {
        _tenant_id: null,
      });
      if (usageRefreshError) {
        console.warn("No se pudo actualizar el snapshot de consumo SaaS", usageRefreshError);
      }
      const [
        { data: tenantData, error: tenantError },
        { data: planData, error: planError },
        { data: eventData, error: eventError },
        { data: brandingData, error: brandingError },
        { data: devData },
        { data: billingNoticeData, error: billingNoticeError },
        { data: notificationData, error: notificationError },
        { data: contractData, error: contractError },
        { data: onboardingProfileData, error: onboardingProfileError },
        { data: onboardingDeliveryData, error: onboardingDeliveryError },
        { data: storageData, error: storageError },
      ] = await Promise.all([
        supabase.rpc("fetch_saas_tenant_overview"),
        supabase.rpc("fetch_saas_plans"),
        supabase.rpc("fetch_saas_operational_events"),
        supabase.rpc("fetch_saas_tenant_branding"),
        supabase.rpc("fetch_platform_operators"),
        supabase
          .from("saas_billing_notices")
          .select(BILLING_NOTICE_COLUMNS)
          .order("created_at", { ascending: false })
          .limit(1000),
        supabase
          .from("saas_customer_notifications")
          .select(NOTIFICATION_COLUMNS)
          .order("created_at", { ascending: false })
          .limit(1000),
        supabase
          .from("saas_tenant_contracts")
          .select(CONTRACT_COLUMNS)
          .order("expires_at", { ascending: true, nullsFirst: false })
          .limit(1000),
        supabase.from("saas_onboarding_profiles").select(ONBOARDING_PROFILE_COLUMNS).limit(1000),
        supabase
          .from("saas_onboarding_deliveries")
          .select(ONBOARDING_DELIVERY_COLUMNS)
          .order("created_at", { ascending: false })
          .limit(1000),
        supabase
          .from("saas_tenant_usage_daily")
          .select(
            "tenant_id,usage_date,records_count,files_count,storage_bytes,plan_storage_limit_bytes,usage_breakdown",
          )
          .order("usage_date", { ascending: false })
          .limit(5000),
      ]);
      if (tenantError)
        setMessage(
          "No se pudo cargar el plano SaaS. Esta vista requiere una sesión autenticada como dueño u operador autorizado.",
        );
      else {
        const rows = (tenantData ?? []) as TenantOverview[];
        setTenants(rows);
        const loadedPlans = (planData?.length ? planData : FALLBACK_PLANS) as Plan[];
        setPlans(
          loadedPlans.map((plan) => ({
            ...plan,
            feature_keys: normalizeFeatureKeys(plan.feature_keys),
          })),
        );
        setEvents((eventData ?? []) as OperationalEvent[]);
        setBranding((brandingData ?? []) as TenantBranding[]);
        setBillingNotices((billingNoticeData ?? []) as SaasBillingNotice[]);
        setInternalNotifications((notificationData ?? []) as SaasInternalNotification[]);
        setContracts((contractData ?? []) as SaasTenantContract[]);
        setOnboardingProfiles((onboardingProfileData ?? []) as SaasOnboardingProfile[]);
        setOnboardingDeliveries((onboardingDeliveryData ?? []) as SaasOnboardingDelivery[]);
        setStorageUsage((storageData ?? []) as TenantStorageUsage[]);
        const operatorRows = (devData ?? []) as Array<{
          id: string;
          email: string;
          active: boolean;
          permissions: Record<string, boolean | string[]>;
          tenant_ids: string[];
        }>;
        setDevOperators(
          operatorRows.map((operator) => ({
            ...operator,
            tenant_ids: operator.tenant_ids ?? [],
          })),
        );

        // Un "permission denied" / tabla inexistente en catálogos opcionales no es
        // un error: simplemente se usa el catálogo local y no se alerta al usuario.
        const isExpectedCatalogIssue = (err: unknown) => {
          const details =
            typeof err === "object" && err !== null
              ? (err as { code?: unknown; message?: unknown })
              : {};
          const code = String(details.code ?? "");
          const msg = String(details.message ?? "").toLowerCase();
          return (
            code === "42501" ||
            code === "42P01" ||
            code === "PGRST116" ||
            code === "PGRST205" ||
            msg.includes("permission denied") ||
            msg.includes("does not exist") ||
            msg.includes("row-level security")
          );
        };

        const notices: string[] = [];
        if (planError && !isExpectedCatalogIssue(planError))
          notices.push("no se pudo leer el catálogo de planes");
        if (eventError && !isExpectedCatalogIssue(eventError))
          notices.push("el monitoreo operacional no está disponible");
        if (brandingError && !isExpectedCatalogIssue(brandingError))
          notices.push("la identidad visual no pudo cargarse");
        if (billingNoticeError && !isExpectedCatalogIssue(billingNoticeError))
          notices.push("los avisos de cobro no pudieron cargarse");
        if (notificationError && !isExpectedCatalogIssue(notificationError))
          notices.push("las comunicaciones no pudieron cargarse");
        if (contractError && !isExpectedCatalogIssue(contractError))
          notices.push("los contratos no pudieron cargarse");
        if (onboardingProfileError && !isExpectedCatalogIssue(onboardingProfileError))
          notices.push("el perfil de onboarding no pudo cargarse");
        if (onboardingDeliveryError && !isExpectedCatalogIssue(onboardingDeliveryError))
          notices.push("el historial de onboarding no pudo cargarse");
        if (storageError && !isExpectedCatalogIssue(storageError))
          notices.push("el consumo de almacenamiento no pudo cargarse");
        if (notices.length) setMessage(`Empresas cargadas; ${notices.join(" y ")}.`);
        setSelectedId((current) =>
          current && rows.some((r) => r.tenant_id === current)
            ? current
            : (rows.find((row) => row.tenant_status !== "cortada")?.tenant_id ??
              rows[0]?.tenant_id ??
              null),
        );
        setBrandingTenantId((current) =>
          current && (brandingData ?? []).some((r: TenantBranding) => r.tenant_id === current)
            ? current
            : ((brandingData ?? [])[0]?.tenant_id ?? null),
        );
        setLastRefresh(new Date());
      }
    } catch (error) {
      console.error("Error cargando el plano SaaS", error);
      setMessage(authorizationErrorMessage(error));
    } finally {
      setLoading(false);
    }
  }, []);

  const loadOverrides = useCallback(async (tenantId: string) => {
    const { data } = await supabase
      .from("saas_tenant_feature_overrides")
      .select("feature_key, enabled")
      .eq("tenant_id", tenantId);
    setOverrides(
      Object.fromEntries(
        ((data ?? []) as { feature_key: string; enabled: boolean }[]).map((row) => [
          row.feature_key,
          row.enabled,
        ]),
      ),
    );
  }, []);

  useEffect(() => {
    void load();
    const timer = window.setInterval(() => void load(), 60000);
    return () => window.clearInterval(timer);
  }, [load]);
  useEffect(() => {
    if (selectedId) void loadOverrides(selectedId);
  }, [selectedId, loadOverrides]);
  useEffect(() => {
    if (activeSection === "captadores")
      void (async () => {
        const { data } = await supabase
          .from("saas_demo_operators")
          .select("id, full_name, email, active, demo_tenant_id")
          .order("full_name");
        setCaptadores((data ?? []) as typeof captadores);
      })();
    if (activeSection === "cartera" || activeSection === "overview")
      void (async () => {
        const { data } = await supabase
          .from("saas_customer_accounts")
          .select(CARTERA_COLUMNS)
          .order("next_payment_date");
        setCartera((data ?? []) as typeof cartera);
      })();
  }, [activeSection]);

  return {
    showTrash,
    setShowTrash,
    tenants,
    setTenants,
    plans,
    setPlans,
    selectedId,
    setSelectedId,
    overrides,
    setOverrides,
    events,
    setEvents,
    storageUsage,
    setStorageUsage,
    loading,
    setLoading,
    busy,
    setBusy,
    message,
    setMessage,
    lastRefresh,
    setLastRefresh,
    showLandingPreview,
    setShowLandingPreview,
    activeSection,
    setActiveSection,
    enteringTenantId,
    setEnteringTenantId,
    captadores,
    setCaptadores,
    devOperators,
    setDevOperators,
    devTeamForm,
    setDevTeamForm,
    cartera,
    setCartera,
    billingNotices,
    setBillingNotices,
    onboardingProfiles,
    setOnboardingProfiles,
    onboardingDeliveries,
    setOnboardingDeliveries,
    internalNotifications,
    setInternalNotifications,
    contracts,
    setContracts,
    carteraForm,
    setCarteraForm,
    contractForm,
    setContractForm,
    eventTenant,
    setEventTenant,
    eventType,
    setEventType,
    eventSearch,
    setEventSearch,
    branding,
    setBranding,
    brandingTenantId,
    setBrandingTenantId,
    brandingSaving,
    setBrandingSaving,
    expandedPortalTenants,
    setExpandedPortalTenants,
    portalWorkers,
    setPortalWorkers,
    portalWorkerErrors,
    setPortalWorkerErrors,
    portalLoadingTenantId,
    setPortalLoadingTenantId,
    portalPreview,
    setPortalPreview,
    portalWorkerSearch,
    setPortalWorkerSearch,
    backupLoading,
    setBackupLoading,
    cloneSource,
    setCloneSource,
    cloneDraft,
    setCloneDraft,
    cloneRoleTemplates,
    setCloneRoleTemplates,
    detailTenantId,
    setDetailTenantId,
    notificationForm,
    setNotificationForm,
    communicationTenantId,
    setCommunicationTenantId,
    onboardingForm,
    setOnboardingForm,
    dashboardTenantQuery,
    setDashboardTenantQuery,
    dashboardHealthFilter,
    setDashboardHealthFilter,
    load,
  };
}
