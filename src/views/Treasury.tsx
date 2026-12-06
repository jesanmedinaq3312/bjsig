import { useState, useMemo } from "react";
import {
  Plus,
  Banknote,
  Trash2,
  Search,
  Building2,
  ExternalLink,
  TrendingUp,
  TrendingDown,
  Wallet,
  FileText,
  Ban,
  Scale,
  FileSpreadsheet,
} from "lucide-react";
import { Card, CardHeader, Button, Badge, EmptyState, Spinner } from "@/components/ui";
import { supabase } from "@/lib/supabase";
import { audit } from "@/lib/audit";
import { useToast } from "@/components/Toast";
import { TreasuryModal } from "./treasury/TreasuryModal";
import { ArqueoTab } from "./treasury/arqueo";
import { ServicesTab } from "./treasury/services";
import { SuppliersTab } from "./treasury/suppliers";
import { TransactionsTab } from "./treasury/transactions";
import { useTreasuryData } from "./treasury/useTreasuryData";
import {
  PAYMENT_METHODS,
  type ExternalService,
  type ServiceForm,
  type Supplier,
  type SupplierForm,
  type Tab,
  type TransactionForm,
  type TreasuryTx,
} from "./treasury/types";
import { useConfirm } from "@/hooks/useConfirm";
import { uploadInvoiceFile, getInvoiceSignedUrl, validateInvoiceFile } from "@/lib/invoices";
import {
  cashSummary,
  monthlyArqueo,
  validateAmount,
  validateTxDate,
  findDuplicateInvoice,
  buildReversal,
  LARGE_AMOUNT_THRESHOLD,
} from "@/lib/finance";
import { ExportService } from "@/lib/export";
import type { AppData } from "@/hooks/useAppData";
import { formatCurrency as fmt, monthLabel } from "./treasury/helpers";

export function TreasuryView({
  data,
  userRole,
  permissions,
}: {
  data: AppData;
  userRole: string;
  permissions?: Record<string, boolean>;
}) {
  const canManage =
    userRole === "superadmin" ||
    userRole === "developer" ||
    permissions?.["can_view_treasury"] === true;
  const canDelete =
    userRole === "superadmin" ||
    userRole === "developer" ||
    permissions?.["can_delete_treasury"] === true;
  const [tab, setTab] = useState<Tab>("transactions");
  const [search, setSearch] = useState("");
  const [modalOpen, setModalOpen] = useState(false);
  const [modalMode, setModalMode] = useState<"tx" | "supplier" | "service">("tx");
  const toast = useToast();
  const { confirm } = useConfirm();

  const [saving, setSaving] = useState(false);
  const [dateFrom, setDateFrom] = useState("");
  const [dateTo, setDateTo] = useState("");
  const [methodFilter, setMethodFilter] = useState("");
  const {
    transactions,
    suppliers,
    services,
    loading,
    allTx,
    reload: loadAll,
  } = useTreasuryData(dateFrom, dateTo);

  const scopedTx = useMemo(
    () => (methodFilter ? allTx.filter((t) => t.payment_method === methodFilter) : allTx),
    [allTx, methodFilter],
  );
  const totals = useMemo(() => cashSummary(scopedTx), [scopedTx]);
  const arqueo = useMemo(() => monthlyArqueo(scopedTx), [scopedTx]);

  const supplierMap = useMemo(() => new Map(suppliers.map((s) => [s.id, s.name])), [suppliers]);
  const workerMap = useMemo(
    () => new Map(data.workers.map((w) => [w.rut, w.full_name])),
    [data.workers],
  );

  const filteredTx = useMemo(() => {
    const q = search.toLowerCase().trim();
    if (!q) return transactions;
    return transactions.filter(
      (t) =>
        t.description.toLowerCase().includes(q) ||
        t.category.toLowerCase().includes(q) ||
        (t.invoice_number ?? "").toLowerCase().includes(q) ||
        (t.worker_rut ? (workerMap.get(t.worker_rut) ?? "").toLowerCase().includes(q) : false),
    );
  }, [transactions, search]); // eslint-disable-line react-hooks/exhaustive-deps -- reviewed dependency set; unstable callback recreation is intentional to avoid loops

  const monthlyServiceCost = useMemo(() => {
    return services.filter((s) => s.is_active).reduce((sum, s) => sum + Number(s.monthly_cost), 0);
  }, [services]);

  async function handleSaveTx(form: TransactionForm) {
    if (saving) return;
    setSaving(true);
    try {
      const amountError = validateAmount(form.amount);
      if (amountError) {
        toast.error("Monto inválido", amountError);
        return;
      }
      const dateError = validateTxDate(form.transaction_date, {
        allowFuture: form.status === "Pendiente",
      });
      if (dateError) {
        toast.error("Fecha inválida", dateError);
        return;
      }
      if (form.amount >= LARGE_AMOUNT_THRESHOLD) {
        const okBig = await confirm({
          title: "Confirmar monto alto",
          message: `Vas a registrar ${fmt(form.amount)}. ¿Confirmas que el monto es correcto?`,
          confirmText: "Sí, registrar",
        });
        if (!okBig) return;
      }
      if (form.invoice_number) {
        const dup = findDuplicateInvoice(transactions, {
          supplier_id: form.supplier_id || null,
          invoice_number: form.invoice_number,
        });
        if (dup) {
          toast.error(
            "Documento duplicado",
            `Ya existe un movimiento con el documento ${form.invoice_number} para ese proveedor.`,
          );
          return;
        }
      }
      let invoiceFilePath: string | null = null;
      if (form.invoice_file) {
        const validationError = validateInvoiceFile(form.invoice_file);
        if (validationError) {
          toast.error("Archivo inválido", validationError);
          return;
        }
      }
      const { data: txData, error } = await supabase
        .from("treasury_transactions")
        .insert({
          type: form.type,
          category: form.category,
          amount: form.amount,
          transaction_date: form.transaction_date,
          description: form.description,
          supplier_id: form.supplier_id || null,
          worker_rut: form.worker_rut || null,
          invoice_number: form.invoice_number || null,
          payment_method: form.payment_method,
          status: form.status,
          created_by: (await supabase.auth.getUser()).data.user?.email ?? null,
        })
        .select("id")
        .single();
      if (error) throw new Error(error.message);
      const txId = txData.id;
      if (form.invoice_file) {
        invoiceFilePath = await uploadInvoiceFile(form.invoice_file, txId);
        const { error: updateErr } = await supabase
          .from("treasury_transactions")
          .update({ invoice_file_path: invoiceFilePath })
          .eq("id", txId);
        if (updateErr) throw new Error(updateErr.message);
      }
      await audit({
        action: "treasury.tx.create",
        entity: "treasury_transactions",
        entity_label: `${form.type === "ingreso" ? "+" : "-"}${form.amount} — ${form.description}${invoiceFilePath ? " (con factura)" : ""}`,
      });
      toast.success("Transacción registrada", form.description);
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("Error", (e as Error).message);
    } finally {
      setSaving(false);
    }
  }

  async function handleViewInvoice(tx: TreasuryTx) {
    if (!tx.invoice_file_path) return;
    try {
      const url = await getInvoiceSignedUrl(tx.invoice_file_path);
      window.open(url, "_blank", "noopener,noreferrer");
    } catch (e) {
      toast.error("Error al abrir factura", (e as Error).message);
    }
  }

  async function handleSaveSupplier(form: SupplierForm) {
    try {
      const { error } = await supabase.from("suppliers").insert({
        name: form.name,
        rut: form.rut || null,
        contact_name: form.contact_name || null,
        contact_email: form.contact_email || null,
        contact_phone: form.contact_phone || null,
        category: form.category,
        payment_terms: form.payment_terms || null,
        notes: form.notes || null,
      });
      if (error) throw new Error(error.message);
      await audit({ action: "supplier.create", entity: "suppliers", entity_label: form.name });
      toast.success("Proveedor creado", form.name);
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("Error", (e as Error).message);
    }
  }

  async function handleSaveService(form: ServiceForm) {
    try {
      const { error } = await supabase.from("external_services").insert({
        service_name: form.service_name,
        supplier_id: form.supplier_id || null,
        category: form.category,
        monthly_cost: form.monthly_cost,
        start_date: form.start_date,
        end_date: form.end_date || null,
        notes: form.notes || null,
      });
      if (error) throw new Error(error.message);
      await audit({
        action: "service.create",
        entity: "external_services",
        entity_label: form.service_name,
      });
      toast.success("Servicio creado", form.service_name);
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("Error", (e as Error).message);
    }
  }

  /** Anula el movimiento y deja un reverso: nunca se borra el historial de caja. */
  async function handleAnnulTx(tx: TreasuryTx) {
    if (tx.status === "Anulado") {
      toast.error("Ya está anulado", tx.description);
      return;
    }
    const ok = await confirm({
      title: "Anular movimiento",
      message: `Se anulará "${tx.description}" por ${fmt(Number(tx.amount))}. Si ya estaba pagado se genera un movimiento de reverso para cuadrar la caja. El registro original se conserva.`,
      confirmText: "Anular",
      type: "danger",
    });
    if (!ok) return;
    try {
      const wasPaid = tx.status === "Pagado";
      const { error } = await supabase
        .from("treasury_transactions")
        .update({ status: "Anulado" })
        .eq("id", tx.id);
      if (error) throw new Error(error.message);
      if (wasPaid) {
        const rev = buildReversal({ ...tx, amount: Number(tx.amount) }, "anulación");
        const { error: revErr } = await supabase.from("treasury_transactions").insert({
          type: rev.type,
          category: rev.category,
          amount: rev.amount,
          transaction_date: rev.transaction_date,
          description: rev.description,
          payment_method: tx.payment_method,
          supplier_id: tx.supplier_id,
          worker_rut: tx.worker_rut,
          status: "Pagado",
          created_by: (await supabase.auth.getUser()).data.user?.email ?? null,
        });
        if (revErr) throw new Error(revErr.message);
      }
      await audit({
        action: "treasury.tx.annul",
        entity: "treasury_transactions",
        entity_id: tx.id,
        entity_label: tx.description,
      });
      toast.success(
        "Movimiento anulado",
        wasPaid ? "Se registró el reverso en caja" : tx.description,
      );
      await loadAll();
    } catch (e) {
      toast.error("Error", (e as Error).message);
    }
  }

  function exportArqueo() {
    ExportService.toExcel(
      arqueo.map((r) => ({
        Mes: monthLabel(r.month),
        "Saldo inicial": r.saldoInicial,
        Ingresos: r.ingresos,
        Egresos: r.egresos,
        "Saldo final": r.saldoFinal,
        Movimientos: r.movimientos,
      })),
      "Arqueo",
      "arqueo_mensual",
    );
  }

  async function handleDeleteSupplier(s: Supplier) {
    const ok = await confirm({
      title: "Eliminar proveedor",
      message: `Se eliminará a ${s.name}.`,
      confirmText: "Eliminar",
      type: "danger",
    });
    if (!ok) return;
    try {
      const { error } = await supabase.from("suppliers").delete().eq("id", s.id);
      if (error) throw new Error(error.message);
      toast.success("Proveedor eliminado", s.name);
      await loadAll();
    } catch (e) {
      toast.error("Error", (e as Error).message);
    }
  }

  if (loading) return <Spinner />;

  const tabs: { key: Tab; label: string; icon: typeof Banknote }[] = [
    { key: "transactions", label: "Movimientos", icon: Wallet },
    { key: "arqueo", label: "Arqueo mensual", icon: Scale },
    { key: "suppliers", label: "Proveedores", icon: Building2 },
    { key: "services", label: "Servicios Externos", icon: ExternalLink },
  ];

  return (
    <div className="space-y-5">
      {/* Summary cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <Card>
          <div className="p-4">
            <div className="flex items-center gap-2 mb-1">
              <TrendingUp size={16} className="text-emerald-600" />
              <span className="text-xs font-medium text-slate-500">Ingresos pagados</span>
            </div>
            <p className="text-2xl font-bold text-emerald-700">{fmt(totals.ingresos)}</p>
            {totals.ingresosPendientes > 0 && (
              <p className="text-xs text-amber-600 mt-1">
                Por cobrar: {fmt(totals.ingresosPendientes)}
              </p>
            )}
          </div>
        </Card>
        <Card>
          <div className="p-4">
            <div className="flex items-center gap-2 mb-1">
              <TrendingDown size={16} className="text-red-600" />
              <span className="text-xs font-medium text-slate-500">Egresos pagados</span>
            </div>
            <p className="text-2xl font-bold text-red-700">{fmt(totals.egresos)}</p>
            {totals.egresosPendientes > 0 && (
              <p className="text-xs text-amber-600 mt-1">
                Comprometido: {fmt(totals.egresosPendientes)}
              </p>
            )}
          </div>
        </Card>
        <Card>
          <div className="p-4">
            <div className="flex items-center gap-2 mb-1">
              <Wallet size={16} className="text-blue-600" />
              <span className="text-xs font-medium text-slate-500">Saldo en caja</span>
            </div>
            <p
              className={`text-2xl font-bold ${totals.balance >= 0 ? "text-blue-700" : "text-red-700"}`}
            >
              {fmt(totals.balance)}
            </p>
            <p className="text-xs text-slate-400 mt-1">{totals.count} movimientos considerados</p>
          </div>
        </Card>
        <Card>
          <div className="p-4">
            <div className="flex items-center gap-2 mb-1">
              <Scale size={16} className="text-violet-600" />
              <span className="text-xs font-medium text-slate-500">Saldo proyectado</span>
            </div>
            <p
              className={`text-2xl font-bold ${totals.balanceProyectado >= 0 ? "text-violet-700" : "text-red-700"}`}
            >
              {fmt(totals.balanceProyectado)}
            </p>
            {monthlyServiceCost > 0 && (
              <p className="text-xs text-slate-400 mt-1">
                Servicios activos: {fmt(monthlyServiceCost)}/mes
              </p>
            )}
          </div>
        </Card>
      </div>

      <Card>
        <div className="p-3 flex flex-wrap items-end gap-3">
          <div>
            <label className="block text-xs text-slate-500 mb-1">Desde</label>
            <input
              type="date"
              value={dateFrom}
              onChange={(e) => setDateFrom(e.target.value)}
              className="px-2 py-1.5 text-sm border border-slate-300 rounded-lg"
            />
          </div>
          <div>
            <label className="block text-xs text-slate-500 mb-1">Hasta</label>
            <input
              type="date"
              value={dateTo}
              onChange={(e) => setDateTo(e.target.value)}
              className="px-2 py-1.5 text-sm border border-slate-300 rounded-lg"
            />
          </div>
          <div>
            <label className="block text-xs text-slate-500 mb-1">Medio de pago</label>
            <select
              value={methodFilter}
              onChange={(e) => setMethodFilter(e.target.value)}
              className="px-2 py-1.5 text-sm border border-slate-300 rounded-lg"
            >
              <option value="">Todos</option>
              {PAYMENT_METHODS.map((m) => (
                <option key={m} value={m}>
                  {m}
                </option>
              ))}
            </select>
          </div>
          {(dateFrom || dateTo || methodFilter) && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => {
                setDateFrom("");
                setDateTo("");
                setMethodFilter("");
              }}
            >
              Limpiar filtros
            </Button>
          )}
        </div>
      </Card>

      <div className="flex items-center justify-between">
        <div className="flex gap-1 border-b border-slate-200">
          {tabs.map((t) => {
            const Icon = t.icon;
            return (
              <button
                key={t.key}
                onClick={() => setTab(t.key)}
                className={`px-4 py-2 text-sm font-medium border-b-2 transition-colors ${tab === t.key ? "border-blue-600 text-blue-600" : "border-transparent text-slate-500 hover:text-slate-700"}`}
              >
                <Icon size={14} className="inline mr-1.5" />
                {t.label}
              </button>
            );
          })}
        </div>
        {canManage && (
          <Button
            size="sm"
            onClick={() => {
              setModalMode(
                tab === "suppliers" ? "supplier" : tab === "services" ? "service" : "tx",
              );
              setModalOpen(true);
            }}
          >
            <Plus size={15} />{" "}
            {tab === "suppliers"
              ? "Nuevo Proveedor"
              : tab === "services"
                ? "Nuevo Servicio"
                : "Nuevo Movimiento"}
          </Button>
        )}
      </div>

      {tab === "transactions" && (
        <TransactionsTab
          filteredTx={filteredTx}
          supplierMap={supplierMap}
          workerMap={workerMap}
          canDelete={canDelete}
          onViewInvoice={(tx) => void handleViewInvoice(tx)}
          onAnnulTx={(tx) => void handleAnnulTx(tx)}
          search={search}
          onSearchChange={setSearch}
        />
      )}

      {tab === "arqueo" && <ArqueoTab arqueo={arqueo} onExport={exportArqueo} />}

      {tab === "suppliers" && (
        <SuppliersTab
          suppliers={suppliers}
          canDelete={canDelete}
          onDelete={(supplier) => void handleDeleteSupplier(supplier)}
        />
      )}

      {tab === "services" && (
        <ServicesTab
          services={services}
          supplierMap={supplierMap}
          monthlyServiceCost={monthlyServiceCost}
        />
      )}

      {modalOpen && (
        <TreasuryModal
          mode={modalMode}
          suppliers={suppliers}
          workers={data.workers}
          onClose={() => setModalOpen(false)}
          onSaveTx={handleSaveTx}
          onSaveSupplier={handleSaveSupplier}
          onSaveService={handleSaveService}
        />
      )}
    </div>
  );
}
