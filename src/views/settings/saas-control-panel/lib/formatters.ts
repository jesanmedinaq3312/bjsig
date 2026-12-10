import type { Plan, TenantOverview } from "../types";

export const FEATURE_LABELS: Record<string, string> = {
  dashboard: "Dashboard",
  workers: "Trabajadores",
  incidents: "Incidentes",
  trainings: "Capacitaciones",
  shifts: "Turnos",
  calendar: "Calendario",
  docs: "Documentación",
  clouddocs: "Documentos nube",
  indicators: "Indicadores",
  iso: "Auditoría ISO",
  performance: "Desempeño",
  vacations: "Vacaciones",
  eppwarehouse: "Bodega EPP",
  communications: "Comunicaciones",
  treasury: "Tesorería",
  commercial: "Comercial",
  payroll: "Nómina",
  medicallicenses: "Licencias médicas",
  extendedfinance: "Finanzas extendidas",
  gdpr: "Privacidad y GDPR",
  terrain: "Control diario de terreno",
  departments: "Departamentos",
  organigrama: "Organigrama",
  finiquitos: "Finiquitos",
  securitytalks: "Charlas de seguridad",
  ipermatrix: "Matriz IPER",
  compliancedocs: "Cumplimiento",
  harassmentreports: "Canal de denuncias",
  securitybreaches: "Brechas de seguridad",
};
export const BRANDING_PREVIEW_COLORS: Record<string, string> = {
  blue: "#2563eb",
  cyan: "#0891b2",
  indigo: "#4f46e5",
  amber: "#d97706",
  orange: "#ea580c",
  emerald: "#059669",
  violet: "#7c3aed",
  green: "#16a34a",
  rose: "#e11d48",
};
export function getBrandingPreviewColor(theme: string): string {
  return /^#[\da-f]{6}$/i.test(theme)
    ? theme
    : (BRANDING_PREVIEW_COLORS[theme] ?? BRANDING_PREVIEW_COLORS.blue);
}
export function normalizeFeatureKeys(
  value: Record<string, boolean> | null | undefined,
): Record<string, boolean> {
  const normalized: Record<string, boolean> = {};
  for (const [key, enabled] of Object.entries(value ?? {})) {
    normalized[key] = enabled;
    if (key.startsWith("can_view_")) normalized[key.slice("can_view_".length)] = enabled;
  }
  if (normalized.finance !== undefined && normalized.extendedfinance === undefined)
    normalized.extendedfinance = normalized.finance;
  return normalized;
}
export const FALLBACK_PLAN_FEATURES: Record<string, string[]> = {
  basico: ["dashboard", "workers", "incidents", "trainings", "calendar", "docs", "indicators"],
  profesional: [
    "dashboard",
    "workers",
    "incidents",
    "trainings",
    "shifts",
    "calendar",
    "docs",
    "clouddocs",
    "indicators",
    "iso",
    "performance",
    "vacations",
    "eppwarehouse",
    "communications",
    "gdpr",
  ],
  enterprise: Object.keys(FEATURE_LABELS),
};
export const FALLBACK_PLANS: Plan[] = Object.entries(FALLBACK_PLAN_FEATURES).map(
  ([code, keys]) => ({
    id: `fallback-${code}`,
    code,
    name: code === "basico" ? "Básico" : code === "profesional" ? "Profesional" : "Enterprise",
    description:
      "Recomendación de vista previa; RLS y la configuración persistida siguen siendo la autoridad.",
    max_users: code === "basico" ? 10 : null,
    feature_keys: Object.fromEntries(keys.map((key) => [key, true])),
  }),
);

export const isPersistedPlanId = (value: string): boolean =>
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(value);

export function statusTone(status: string | null) {
  if (status === "healthy" || status === "active" || status === "activa")
    return "bg-emerald-50 text-emerald-700 ring-emerald-200";
  if (status === "planned" || status === "trial" || status === "provisioning")
    return "bg-amber-50 text-amber-700 ring-amber-200";
  if (status === "failed" || status === "degraded" || status === "stopped")
    return "bg-red-50 text-red-700 ring-red-200";
  return "bg-slate-100 text-slate-600 ring-slate-200";
}

export function tenantLifecycleLabel(status: TenantOverview["tenant_status"]): string {
  if (status === "suspendida") return "Suspendida";
  if (status === "cortada") return "Archivada";
  if (status === "pendiente") return "Pendiente";
  return "Activa";
}

export function tenantLifecycleTone(status: TenantOverview["tenant_status"]): string {
  if (status === "suspendida") return "bg-amber-50 text-amber-700 ring-amber-200";
  if (status === "cortada") return "bg-slate-100 text-slate-600 ring-slate-300";
  if (status === "pendiente") return "bg-blue-50 text-blue-700 ring-blue-200";
  return "bg-emerald-50 text-emerald-700 ring-emerald-200";
}

export function formatClp(value: number): string {
  return new Intl.NumberFormat("es-CL", {
    style: "currency",
    currency: "CLP",
    maximumFractionDigits: 0,
  }).format(value || 0);
}

export function formatShortDate(value: string | null | undefined): string {
  if (!value) return "Sin fecha";
  return new Intl.DateTimeFormat("es-CL", { day: "2-digit", month: "short" }).format(
    new Date(`${value}T12:00:00`),
  );
}

export function billingNoticeStatusPresentation(status: string): {
  label: string;
  className: string;
} {
  if (status === "paid") return { label: "Pagado", className: "bg-emerald-50 text-emerald-700" };
  if (status === "overdue") return { label: "Vencido", className: "bg-red-50 text-red-700" };
  if (status === "draft") return { label: "Borrador", className: "bg-slate-100 text-slate-600" };
  if (status === "cancelled") return { label: "Anulado", className: "bg-slate-100 text-slate-500" };
  return { label: "Pendiente", className: "bg-amber-50 text-amber-700" };
}

export function formatBytes(value: number | null | undefined): string {
  const bytes = Number(value ?? 0);
  if (!bytes) return "0 B";
  const units = ["B", "KB", "MB", "GB", "TB"];
  const index = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
  return `${(bytes / 1024 ** index).toFixed(index ? 1 : 0)} ${units[index]}`;
}

export function formatUsageLabel(tableName: string): string {
  const labels: Record<string, string> = {
    workers: "Trabajadores",
    departments: "Departamentos",
    daily_shifts: "Turnos diarios",
    incidents_ds44: "Incidentes",
    worker_documents: "Documentos de trabajadores",
    payroll_items: "Ítems de nómina",
    payroll_periods: "Períodos de nómina",
    training_attendance: "Asistencia a capacitaciones",
    activity_logs: "Auditoría",
    data_consent: "Consentimientos",
    vacation_balances: "Saldos de vacaciones",
  };
  return labels[tableName] ?? tableName.replaceAll("_", " ");
}
