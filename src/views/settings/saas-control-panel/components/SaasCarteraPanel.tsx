import { FileText, Plus, Send, WalletCards } from "lucide-react";
import { Button, Modal } from "@/components/ui";
import { getEffectiveBillingNoticeStatus } from "@/lib/saasBilling";
import { toLocalDateString } from "@/lib/saasBilling";
import type { CarteraForm, SaasBillingNotice, SaasCarteraAccount, TenantOverview } from "../types";
import {
  billingNoticeStatusPresentation,
  formatClp,
  formatShortDate,
  statusTone,
} from "../lib/formatters";

type BillingMetrics = {
  monthlyGross: number;
  upcoming: SaasBillingNotice[];
  overdue: SaasBillingNotice[];
};

interface SaasCarteraPanelProps {
  tenants: TenantOverview[];
  liveTenants: TenantOverview[];
  cartera: SaasCarteraAccount[];
  carteraForm: CarteraForm | null;
  billingNotices: SaasBillingNotice[];
  billingMetrics: BillingMetrics;
  busy: boolean;
  onOpenCarteraForm: (account?: SaasCarteraAccount) => void;
  onSaveCarteraForm: () => void;
  onEditCartera: (account: SaasCarteraAccount) => void;
  onDeleteCartera: (account: SaasCarteraAccount) => void;
  onGenerateBillingNotice: (account: SaasCarteraAccount) => void;
  onSetCarteraForm: (form: CarteraForm | null) => void;
  onNotifyDue: (account: SaasCarteraAccount, tenantName: string) => void;
}

export function SaasCarteraPanel({
  tenants,
  liveTenants,
  cartera,
  carteraForm,
  billingNotices,
  billingMetrics,
  busy,
  onOpenCarteraForm,
  onSaveCarteraForm,
  onEditCartera,
  onDeleteCartera,
  onGenerateBillingNotice,
  onSetCarteraForm,
  onNotifyDue,
}: SaasCarteraPanelProps) {
  return (
    <>
      <section className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 px-5 py-4">
          <div className="flex items-center gap-2">
            <WalletCards size={17} className="text-blue-600" />
            <div>
              <h2 className="text-sm font-black text-slate-900">Cartera de clientes</h2>
              <p className="mt-1 text-xs text-slate-500">
                Cada cuenta está vinculada por tenant_id a una empresa.
              </p>
            </div>
          </div>
          <button
            onClick={() => onOpenCarteraForm()}
            disabled={busy}
            className="inline-flex items-center gap-1.5 rounded-xl bg-blue-600 px-3 py-2 text-xs font-bold text-white disabled:opacity-50"
          >
            <Plus size={14} /> Nueva cuenta
          </button>
        </div>
        <div className="grid gap-3 border-b border-slate-100 bg-slate-50/60 p-4 sm:grid-cols-3">
          <div className="rounded-2xl border border-blue-100 bg-white p-3">
            <span className="text-[11px] font-bold text-slate-500">MRR bruto</span>
            <strong className="mt-1 block text-lg font-black text-slate-900">
              {formatClp(billingMetrics.monthlyGross)}
            </strong>
          </div>
          <div className="rounded-2xl border border-amber-100 bg-white p-3">
            <span className="text-[11px] font-bold text-slate-500">Próximos 30 días</span>
            <strong className="mt-1 block text-lg font-black text-amber-700">
              {formatClp(
                billingMetrics.upcoming.reduce(
                  (total, notice) => total + Number(notice.total_amount ?? 0),
                  0,
                ),
              )}
            </strong>
          </div>
          <div className="rounded-2xl border border-red-100 bg-white p-3">
            <span className="text-[11px] font-bold text-slate-500">Vencido</span>
            <strong className="mt-1 block text-lg font-black text-red-700">
              {formatClp(
                billingMetrics.overdue.reduce(
                  (total, notice) => total + Number(notice.total_amount ?? 0),
                  0,
                ),
              )}
            </strong>
          </div>
        </div>
        {billingNotices.length > 0 && (
          <div className="border-b border-slate-100 px-5 py-4">
            <div className="flex items-center justify-between gap-3">
              <div>
                <h3 className="text-xs font-black text-slate-900">Avisos generados</h3>
                <p className="mt-1 text-[11px] text-slate-500">
                  Documentos preliminares para revisar y enviar por el canal de cobranza.
                </p>
              </div>
              <span className="rounded-full bg-slate-100 px-2 py-1 text-[10px] font-bold text-slate-600">
                {billingNotices.length} avisos
              </span>
            </div>
            <div className="mt-3 grid gap-2 lg:grid-cols-2">
              {billingNotices.slice(0, 6).map((notice) => {
                const tenant = tenants.find((item) => item.tenant_id === notice.tenant_id);
                const effectiveStatus = getEffectiveBillingNoticeStatus(
                  notice.status,
                  notice.due_date,
                  toLocalDateString(new Date()),
                );
                const statusPresentation = billingNoticeStatusPresentation(effectiveStatus);
                return (
                  <div
                    key={notice.id}
                    className="flex items-center gap-3 rounded-xl border border-slate-100 bg-slate-50/70 px-3 py-2"
                  >
                    <div className="min-w-0 flex-1">
                      <strong className="block truncate text-[11px] text-slate-800">
                        {notice.folio} · {tenant?.tenant_name ?? "Empresa"}
                      </strong>
                      <span className="text-[10px] text-slate-500">
                        Vence {formatShortDate(notice.due_date)} ·{" "}
                        {formatClp(Number(notice.total_amount))}
                      </span>
                    </div>
                    <span
                      className={`rounded-full px-2 py-1 text-[10px] font-bold ${statusPresentation.className}`}
                    >
                      {statusPresentation.label}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>
        )}
        <div className="divide-y divide-slate-100">
          {cartera.map((account) => {
            const tenant = tenants.find((item) => item.tenant_id === account.tenant_id);
            return (
              <div key={account.id} className="flex flex-wrap items-center gap-3 px-5 py-3">
                <div className="min-w-[180px] flex-1">
                  <strong className="block text-xs text-slate-800">
                    {tenant?.tenant_name ?? "Empresa no encontrada"}
                  </strong>
                  <span className="text-[10px] text-slate-500">
                    {account.company_rut ?? "RUT pendiente"} · próximo pago:{" "}
                    {formatShortDate(account.next_payment_date)} ·{" "}
                    {account.legal_representative_name ?? "representante pendiente"}
                  </span>
                </div>
                <span className="text-xs font-bold text-slate-700">
                  ${account.monthly_amount ?? 0} + IVA ${account.iva_amount ?? 0}
                </span>
                <span
                  className={`rounded-full px-2 py-1 text-[10px] font-bold ${statusTone(account.payment_status)}`}
                >
                  {account.payment_status}
                </span>
                <button
                  onClick={() => onOpenCarteraForm(account)}
                  className="rounded-lg border border-slate-200 px-2.5 py-1.5 text-[10px] font-bold"
                >
                  Editar
                </button>
                <button
                  onClick={() => void onDeleteCartera(account)}
                  className="rounded-lg border border-red-200 px-2.5 py-1.5 text-[10px] font-bold text-red-700"
                >
                  Eliminar
                </button>
                <button
                  onClick={() => void onGenerateBillingNotice(account)}
                  disabled={busy}
                  className="inline-flex items-center gap-1 rounded-lg border border-blue-200 px-2.5 py-1.5 text-[10px] font-bold text-blue-700 disabled:opacity-50"
                >
                  <FileText size={12} /> Aviso PDF
                </button>
                <button
                  onClick={() => onNotifyDue(account, tenant?.tenant_name ?? "la empresa")}
                  className="inline-flex items-center gap-1 rounded-lg border border-slate-200 px-2.5 py-1.5 text-[10px] font-bold text-slate-700"
                >
                  <Send size={12} /> Avisar
                </button>
              </div>
            );
          })}
          {cartera.length === 0 && (
            <div className="p-10 text-center text-sm text-slate-500">
              Aún no hay cuentas de cartera.
            </div>
          )}
        </div>
      </section>

      {carteraForm && (
        <Modal
          open
          onClose={() => onSetCarteraForm(null)}
          title={carteraForm.id ? "Editar cliente y calendario" : "Vincular nuevo cliente"}
        >
          <div className="space-y-4">
            <p className="text-xs text-slate-500">
              Selecciona la empresa, define el monto y programa el próximo pago.
            </p>
            <div className="grid gap-3 sm:grid-cols-2">
              <label className="text-xs font-bold text-slate-700">
                Empresa
                <select
                  value={carteraForm.tenant_id}
                  onChange={(e) =>
                    onSetCarteraForm({
                      ...carteraForm,
                      tenant_id: e.target.value,
                    })
                  }
                  className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs"
                >
                  <option value="">Seleccionar empresa</option>
                  {liveTenants.map((tenant) => (
                    <option key={tenant.tenant_id} value={tenant.tenant_id}>
                      {tenant.tenant_name}
                    </option>
                  ))}
                </select>
              </label>
              <label className="text-xs font-bold text-slate-700">
                Estado
                <select
                  value={carteraForm.payment_status}
                  onChange={(e) =>
                    onSetCarteraForm({
                      ...carteraForm,
                      payment_status: e.target.value,
                    })
                  }
                  className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs"
                >
                  <option value="pending">Pendiente</option>
                  <option value="paid">Pagado</option>
                  <option value="overdue">Vencido</option>
                  <option value="paused">Pausado</option>
                </select>
              </label>
              <label className="text-xs font-bold text-slate-700">
                RUT empresa
                <input
                  value={carteraForm.company_rut}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, company_rut: e.target.value })
                  }
                  placeholder="77.401.522-1"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                Representante legal
                <input
                  value={carteraForm.legal_representative_name}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, legal_representative_name: e.target.value })
                  }
                  placeholder="Nombre completo"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                RUT representante
                <input
                  value={carteraForm.legal_representative_rut}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, legal_representative_rut: e.target.value })
                  }
                  placeholder="12.345.678-9"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                Email de cobro
                <input
                  type="email"
                  value={carteraForm.billing_email}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, billing_email: e.target.value })
                  }
                  placeholder="cobranzas@empresa.cl"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                Monto mensual sin IVA
                <input
                  type="number"
                  min="0"
                  value={carteraForm.monthly_amount}
                  onChange={(e) =>
                    onSetCarteraForm({
                      ...carteraForm,
                      monthly_amount: e.target.value,
                      iva_amount: String(Math.round(Number(e.target.value || 0) * 0.19)),
                    })
                  }
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                IVA
                <input
                  type="number"
                  min="0"
                  value={carteraForm.iva_amount}
                  onChange={(e) =>
                    onSetCarteraForm({
                      ...carteraForm,
                      iva_amount: e.target.value,
                    })
                  }
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                Próximo pago
                <input
                  type="date"
                  value={carteraForm.next_payment_date}
                  onChange={(e) =>
                    onSetCarteraForm({
                      ...carteraForm,
                      next_payment_date: e.target.value,
                    })
                  }
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                Día habitual de pago
                <input
                  type="number"
                  min="1"
                  max="31"
                  value={carteraForm.payment_day}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, payment_day: e.target.value })
                  }
                  placeholder="30"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700 sm:col-span-2">
                Dirección de facturación
                <input
                  value={carteraForm.billing_address}
                  onChange={(e) =>
                    onSetCarteraForm({ ...carteraForm, billing_address: e.target.value })
                  }
                  placeholder="Dirección comercial"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
              <label className="text-xs font-bold text-slate-700 sm:col-span-2">
                Notas
                <input
                  value={carteraForm.notes}
                  onChange={(e) => onSetCarteraForm({ ...carteraForm, notes: e.target.value })}
                  placeholder="Contacto, condiciones o recordatorio"
                  className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-xs"
                />
              </label>
            </div>
            <div className="flex justify-end gap-2">
              <Button variant="outline" onClick={() => onSetCarteraForm(null)}>
                Cancelar
              </Button>
              <Button
                onClick={() => void onSaveCarteraForm()}
                disabled={busy || !carteraForm.tenant_id}
              >
                {busy ? "Guardando…" : "Guardar calendario"}
              </Button>
            </div>
          </div>
        </Modal>
      )}
    </>
  );
}
