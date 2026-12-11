import {
  ArrowUpRight,
  Copy,
  Edit3,
  Loader2,
  Mail,
  PauseCircle,
  Plus,
  RotateCcw,
  Trash2,
} from "lucide-react";
import type { TenantBranding, TenantOverview } from "../types";
import { statusTone, tenantLifecycleLabel, tenantLifecycleTone } from "../lib/formatters";
import { TenantAvatar } from "./IdentityAvatars";

interface TenantDirectoryPanelProps {
  tenants: TenantOverview[];
  branding: TenantBranding[];
  showTrash: boolean;
  busy: boolean;
  enteringTenantId: string | null;
  onCreateTenant: () => void | Promise<void>;
  onToggleTrash: (show: boolean) => void;
  onSelectTenant: (tenant: TenantOverview) => void;
  onOpenOnboarding: (tenant: TenantOverview) => void | Promise<void>;
  onOpenClone: (tenant: TenantOverview) => void;
  onEditTenant: (tenant: TenantOverview) => void | Promise<void>;
  onSetTenantLifecycle: (
    tenant: TenantOverview,
    nextStatus: "activa" | "suspendida" | "cortada",
  ) => void | Promise<void>;
  onEnterCompany: (tenant: TenantOverview) => void | Promise<void>;
}

export function TenantDirectoryPanel({
  tenants,
  branding,
  showTrash,
  busy,
  enteringTenantId,
  onCreateTenant,
  onToggleTrash,
  onSelectTenant,
  onOpenOnboarding,
  onOpenClone,
  onEditTenant,
  onSetTenantLifecycle,
  onEnterCompany,
}: TenantDirectoryPanelProps) {
  return (
    <section className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 px-5 py-4">
        <div>
          <h2 className="text-sm font-black text-slate-900">Directorio de empresas</h2>
          <p className="mt-1 text-xs text-slate-500">
            Selecciona una empresa para administrar acceso, suscripción y operación.
          </p>
        </div>
        <button
          type="button"
          onClick={() => void onCreateTenant()}
          className="inline-flex items-center gap-1.5 rounded-xl bg-blue-600 px-3 py-2 text-xs font-bold text-white hover:bg-blue-700"
        >
          <Plus size={14} /> Nueva empresa
        </button>
      </div>
      <div className="flex gap-1 border-b border-slate-100 px-5 py-2">
        <button
          type="button"
          onClick={() => onToggleTrash(false)}
          className={`rounded-lg px-3 py-1.5 text-[11px] font-bold ${!showTrash ? "bg-blue-50 text-blue-700" : "text-slate-500 hover:bg-slate-50"}`}
        >
          Empresas ({tenants.filter((t) => t.tenant_status !== "cortada").length})
        </button>
        <button
          type="button"
          onClick={() => onToggleTrash(true)}
          className={`inline-flex items-center gap-1 rounded-lg px-3 py-1.5 text-[11px] font-bold ${showTrash ? "bg-blue-50 text-blue-700" : "text-slate-500 hover:bg-slate-50"}`}
        >
          <Trash2 size={13} /> Papelera (
          {tenants.filter((t) => t.tenant_status === "cortada").length})
        </button>
      </div>
      <div className="divide-y divide-slate-100">
        {showTrash && !tenants.some((t) => t.tenant_status === "cortada") && (
          <p className="px-5 py-8 text-center text-xs text-slate-500">La papelera está vacía.</p>
        )}
        {tenants
          .filter((t) => (t.tenant_status === "cortada") === showTrash)
          .map((tenant) => (
            <div
              key={tenant.tenant_id}
              className="flex min-h-16 flex-wrap items-center gap-3 px-5 py-3"
            >
              <TenantAvatar tenant={tenant} branding={branding} size={40} />
              <div className="min-w-[180px] flex-1">
                <strong className="block text-sm text-slate-800">{tenant.tenant_name}</strong>
                <span className="text-[11px] text-slate-500">
                  {tenant.tenant_slug} · {tenant.member_count} usuarios ·{" "}
                  {tenant.isolation_mode ?? "tenant"}
                </span>
              </div>
              <span className="rounded-full bg-slate-100 px-2 py-1 text-[10px] font-bold text-slate-600">
                {tenant.plan_name ?? "Sin plan"}
              </span>
              <span
                className={`rounded-full px-2 py-1 text-[10px] font-bold ring-1 ${statusTone(tenant.deployment_status)}`}
              >
                {tenant.deployment_status ?? "sin estado"}
              </span>
              <span
                className={`rounded-full px-2 py-1 text-[10px] font-bold ring-1 ${tenantLifecycleTone(tenant.tenant_status)}`}
              >
                {tenantLifecycleLabel(tenant.tenant_status)}
              </span>
              <button
                onClick={() => onSelectTenant(tenant)}
                className="rounded-lg border border-slate-200 px-2.5 py-1.5 text-[11px] font-bold text-slate-600 hover:bg-slate-50"
              >
                Configurar
              </button>
              <button
                onClick={() => void onOpenOnboarding(tenant)}
                disabled={busy}
                className="inline-flex items-center gap-1 rounded-lg border border-violet-200 bg-violet-50 px-2.5 py-1.5 text-[11px] font-bold text-violet-700 hover:bg-violet-100 disabled:opacity-50"
              >
                <Mail size={13} /> Bienvenida
              </button>
              <button
                onClick={() => onOpenClone(tenant)}
                disabled={busy}
                title="Crear una empresa nueva con la misma configuración"
                className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-blue-50 px-2.5 py-1.5 text-[11px] font-bold text-blue-700 hover:bg-blue-100 disabled:opacity-50"
              >
                <Copy size={13} /> Clonar
              </button>
              <button
                onClick={() => void onEditTenant(tenant)}
                disabled={busy}
                className="inline-flex items-center gap-1 rounded-lg border border-slate-200 px-2.5 py-1.5 text-[11px] font-bold text-slate-600 hover:bg-slate-50 disabled:opacity-50"
              >
                <Edit3 size={13} /> Editar
              </button>
              {!showTrash && (
                <>
                  <button
                    type="button"
                    onClick={() =>
                      void onSetTenantLifecycle(
                        tenant,
                        tenant.tenant_active ? "suspendida" : "activa",
                      )
                    }
                    disabled={busy}
                    title={
                      tenant.tenant_active
                        ? "Suspender sistema por impago o pausa manual"
                        : "Reactivar sistema y accesos de la empresa"
                    }
                    className={`inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-[11px] font-bold disabled:opacity-50 ${tenant.tenant_active ? "border-amber-200 bg-amber-50 text-amber-800 hover:bg-amber-100" : "border-emerald-200 bg-emerald-50 text-emerald-800 hover:bg-emerald-100"}`}
                  >
                    {tenant.tenant_active ? <PauseCircle size={13} /> : <RotateCcw size={13} />}
                    {tenant.tenant_active ? "Pausar sistema" : "Reactivar sistema"}
                  </button>
                </>
              )}
              {tenant.tenant_status === "cortada" ? (
                <button
                  type="button"
                  onClick={() => void onSetTenantLifecycle(tenant, "activa")}
                  disabled={busy}
                  className="inline-flex items-center gap-1 rounded-lg border border-emerald-200 bg-emerald-50 px-2.5 py-1.5 text-[11px] font-bold text-emerald-700 hover:bg-emerald-100 disabled:opacity-50"
                >
                  <RotateCcw size={13} /> Restaurar
                </button>
              ) : (
                <button
                  type="button"
                  onClick={() => void onSetTenantLifecycle(tenant, "cortada")}
                  disabled={busy}
                  title="Mover a la papelera sin borrar datos"
                  className="inline-flex items-center gap-1 rounded-lg border border-red-200 bg-red-50 px-2.5 py-1.5 text-[11px] font-bold text-red-700 hover:bg-red-100 disabled:opacity-50"
                >
                  <Trash2 size={13} /> Mover a papelera
                </button>
              )}
              <button
                onClick={() => void onEnterCompany(tenant)}
                disabled={busy || !tenant.tenant_active}
                className="inline-flex min-w-[92px] items-center justify-center gap-1 rounded-lg bg-blue-600 px-2.5 py-1.5 text-[11px] font-bold text-white hover:bg-blue-700 disabled:opacity-50"
              >
                {enteringTenantId === tenant.tenant_id ? (
                  <>
                    <Loader2 size={13} className="animate-spin" /> Entrando…
                  </>
                ) : (
                  <>
                    <ArrowUpRight size={13} /> Entrar
                  </>
                )}
              </button>
            </div>
          ))}
      </div>
    </section>
  );
}
