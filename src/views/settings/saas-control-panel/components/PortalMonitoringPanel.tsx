import { ArrowUpRight, ChevronRight, Eye, Search } from "lucide-react";
import { Spinner } from "@/components/ui";
import type { TenantBranding, TenantOverview } from "../types";
import { CompanyIdentityAvatar, TenantAvatar } from "./IdentityAvatars";

type PortalWorker = {
  id: string;
  rut: string;
  full_name: string;
  email: string | null;
  position: string | null;
};

type PortalMonitoringPanelProps = {
  liveTenants: TenantOverview[];
  branding: TenantBranding[];
  expandedPortalTenants: Set<string>;
  portalWorkers: Record<string, PortalWorker[]>;
  portalWorkerErrors: Record<string, string>;
  portalLoadingTenantId: string | null;
  portalWorkerSearch: string;
  busy: boolean;
  loading: boolean;
  onSearchChange: (value: string) => void;
  onToggleTenant: (tenant: TenantOverview) => void | Promise<void>;
  onOpenPreview: (tenant: TenantOverview, worker: PortalWorker) => void | Promise<void>;
  onOpenPreviewInNewTab: (tenant: TenantOverview, worker: PortalWorker) => void;
};

export function PortalMonitoringPanel({
  liveTenants,
  branding,
  expandedPortalTenants,
  portalWorkers,
  portalWorkerErrors,
  portalLoadingTenantId,
  portalWorkerSearch,
  busy,
  loading,
  onSearchChange,
  onToggleTenant,
  onOpenPreview,
  onOpenPreviewInNewTab,
}: PortalMonitoringPanelProps) {
  return (
    <section className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm">
      <div className="border-b border-slate-100 px-5 py-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-2">
            <Eye size={17} className="text-emerald-600" />
            <div>
              <h2 className="text-sm font-black text-slate-900">
                Monitoreo de Portales del Trabajador
              </h2>
              <p className="mt-1 text-xs text-slate-500">
                Despliega una empresa, selecciona un trabajador y abre su portal aislado para
                monitoreo Dev Team.
              </p>
            </div>
          </div>
          <div className="relative w-full sm:w-72">
            <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
            <input
              value={portalWorkerSearch}
              onChange={(event) => onSearchChange(event.target.value)}
              placeholder="Buscar trabajador por nombre…"
              aria-label="Buscar trabajador por nombre"
              className="w-full rounded-xl border border-slate-200 py-2 pl-9 pr-3 text-xs outline-none focus:ring-2 focus:ring-emerald-500"
            />
          </div>
        </div>
      </div>
      <div className="divide-y divide-slate-100">
        {liveTenants.map((tenant) => {
          const expanded = expandedPortalTenants.has(tenant.tenant_id);
          const workers = (portalWorkers[tenant.tenant_id] ?? []).filter((worker) =>
            `${worker.full_name} ${worker.rut} ${worker.email ?? ""}`
              .toLowerCase()
              .includes(portalWorkerSearch.trim().toLowerCase()),
          );
          const workerError = portalWorkerErrors[tenant.tenant_id];
          return (
            <div key={tenant.tenant_id}>
              <button
                type="button"
                onClick={() => void onToggleTenant(tenant)}
                className="flex w-full items-center gap-3 px-5 py-4 text-left hover:bg-slate-50"
              >
                <ChevronRight
                  size={16}
                  className={`text-slate-400 transition-transform ${expanded ? "rotate-90" : ""}`}
                />
                <TenantAvatar tenant={tenant} branding={branding} size={36} />
                <span className="min-w-0 flex-1">
                  <strong className="block truncate text-sm text-slate-800">
                    {tenant.tenant_name}
                  </strong>
                  <span className="text-[11px] text-slate-500">
                    {tenant.tenant_slug} · {tenant.member_count} usuarios ·{" "}
                    {tenant.isolation_mode ?? "tenant"}
                  </span>
                </span>
                <span className="rounded-full bg-slate-100 px-2 py-1 text-[10px] font-bold text-slate-600">
                  {portalWorkers[tenant.tenant_id]?.length ?? "—"} trabajadores
                </span>
              </button>
              {expanded && (
                <div className="bg-slate-50/70 px-5 pb-4 pl-12">
                  {portalLoadingTenantId === tenant.tenant_id ? (
                    <div className="flex items-center gap-2 py-4 text-xs text-slate-500">
                      <Spinner /> Cargando trabajadores…
                    </div>
                  ) : workerError ? (
                    <p className="py-4 text-xs text-red-700">
                      No se pudo cargar la lista: {workerError}
                    </p>
                  ) : workers.length === 0 ? (
                    <p className="py-4 text-xs text-slate-500">
                      No hay trabajadores registrados en esta empresa.
                    </p>
                  ) : (
                    <div className="divide-y divide-slate-200 rounded-xl border border-slate-200 bg-white">
                      {workers.map((worker) => (
                        <div
                          key={worker.id}
                          className="flex flex-wrap items-center gap-3 px-3 py-2.5"
                        >
                          <CompanyIdentityAvatar name={worker.full_name} size={34} />
                          <div className="min-w-[180px] flex-1">
                            <strong className="block text-xs text-slate-800">
                              {worker.full_name}
                            </strong>
                            <span className="text-[10px] text-slate-500">
                              {worker.rut} · {worker.position ?? "Sin cargo"} ·{" "}
                              {worker.email ?? "Sin correo"}
                            </span>
                          </div>
                          <div className="flex items-center gap-1.5">
                            <button
                              type="button"
                              onClick={() => void onOpenPreview(tenant, worker)}
                              disabled={busy || !worker.email}
                              className="inline-flex items-center gap-1 rounded-lg bg-emerald-600 px-2.5 py-1.5 text-[10px] font-bold text-white hover:bg-emerald-700 disabled:cursor-not-allowed disabled:opacity-50"
                            >
                              <Eye size={12} /> Previsualizar
                            </button>
                            <button
                              type="button"
                              onClick={() => onOpenPreviewInNewTab(tenant, worker)}
                              disabled={!worker.email}
                              className="inline-flex items-center gap-1 rounded-lg border border-emerald-200 px-2.5 py-1.5 text-[10px] font-bold text-emerald-700 hover:bg-emerald-50 disabled:cursor-not-allowed disabled:opacity-50"
                            >
                              <ArrowUpRight size={12} /> Nueva pestaña
                            </button>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </div>
          );
        })}
        {!loading && liveTenants.length === 0 && (
          <div className="p-10 text-center text-sm text-slate-500">No hay empresas cargadas.</div>
        )}
      </div>
    </section>
  );
}
