import { useState } from "react";
import { Upload, Wallet } from "lucide-react";
import { Button, Input, Modal, Select, Textarea } from "@/components/ui";
import type { Worker } from "@/lib/types";
import {
  PAYMENT_METHODS,
  SERVICE_CATEGORIES,
  SUPPLIER_CATEGORIES,
  TX_CATEGORIES,
  type Supplier,
  type SupplierForm,
  type TransactionForm,
} from "./types";

export function TreasuryModal({
  mode,
  suppliers,
  workers,
  onClose,
  onSaveTx,
  onSaveSupplier,
  onSaveService,
}: {
  mode: "tx" | "supplier" | "service";
  suppliers: Supplier[];
  workers: Worker[];
  onClose: () => void;
  onSaveTx: (form: {
    type: string;
    category: string;
    amount: number;
    transaction_date: string;
    description: string;
    supplier_id: string;
    worker_rut: string;
    invoice_number: string;
    payment_method: string;
    status: string;
    invoice_file: File | null;
  }) => Promise<void>;
  onSaveSupplier: (form: {
    name: string;
    rut: string;
    contact_name: string;
    contact_email: string;
    contact_phone: string;
    category: string;
    payment_terms: string;
    notes: string;
  }) => Promise<void>;
  onSaveService: (form: {
    service_name: string;
    supplier_id: string;
    category: string;
    monthly_cost: number;
    start_date: string;
    end_date: string;
    notes: string;
  }) => Promise<void>;
}) {
  const [saving, setSaving] = useState(false);
  const [txForm, setTxForm] = useState({
    type: "egreso",
    category: "General",
    amount: 0,
    transaction_date: new Date().toISOString().slice(0, 10),
    description: "",
    supplier_id: "",
    worker_rut: "",
    invoice_number: "",
    payment_method: "Transferencia",
    status: "Pagado",
  });
  const [invoiceFile, setInvoiceFile] = useState<File | null>(null);
  const [supForm, setSupForm] = useState({
    name: "",
    rut: "",
    contact_name: "",
    contact_email: "",
    contact_phone: "",
    category: "General",
    payment_terms: "",
    notes: "",
  });
  const [svcForm, setSvcForm] = useState({
    service_name: "",
    supplier_id: "",
    category: "General",
    monthly_cost: 0,
    start_date: new Date().toISOString().slice(0, 10),
    end_date: "",
    notes: "",
  });

  const titles: Record<typeof mode, string> = {
    tx: "Nuevo Movimiento",
    supplier: "Nuevo Proveedor",
    service: "Nuevo Servicio Externo",
  };

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setSaving(true);
    try {
      if (mode === "tx") await onSaveTx({ ...txForm, invoice_file: invoiceFile });
      else if (mode === "supplier") await onSaveSupplier(supForm);
      else if (mode === "service") await onSaveService(svcForm);
    } finally {
      setSaving(false);
    }
  }

  return (
    <Modal open onClose={onClose} title={titles[mode]} size="md">
      <form onSubmit={submit} className="space-y-4">
        {mode === "tx" && (
          <>
            <div className="grid grid-cols-2 gap-3">
              <Select
                label="Tipo"
                value={txForm.type}
                onChange={(e) => setTxForm({ ...txForm, type: e.target.value })}
              >
                <option value="egreso">Egreso</option>
                <option value="ingreso">Ingreso</option>
              </Select>
              <Select
                label="Categoría"
                value={txForm.category}
                onChange={(e) => setTxForm({ ...txForm, category: e.target.value })}
              >
                {TX_CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </Select>
            </div>
            <Input
              label="Descripción"
              required
              value={txForm.description}
              onChange={(e) => setTxForm({ ...txForm, description: e.target.value })}
            />
            <div className="grid grid-cols-2 gap-3">
              <Input
                label="Monto ($)"
                type="number"
                required
                value={txForm.amount}
                onChange={(e) =>
                  setTxForm({ ...txForm, amount: parseInt(e.target.value, 10) || 0 })
                }
              />
              <Input
                label="Fecha"
                type="date"
                required
                value={txForm.transaction_date}
                onChange={(e) => setTxForm({ ...txForm, transaction_date: e.target.value })}
              />
            </div>
            <Select
              label="Proveedor (opcional)"
              value={txForm.supplier_id}
              onChange={(e) => setTxForm({ ...txForm, supplier_id: e.target.value })}
            >
              <option value="">Sin proveedor</option>
              {suppliers.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name}
                </option>
              ))}
            </Select>
            <Select
              label="Trabajador vinculado (opcional)"
              value={txForm.worker_rut}
              onChange={(e) => setTxForm({ ...txForm, worker_rut: e.target.value })}
            >
              <option value="">Sin trabajador</option>
              {workers.map((w) => (
                <option key={w.rut} value={w.rut}>
                  {w.full_name} ({w.rut})
                </option>
              ))}
            </Select>
            {txForm.worker_rut &&
              (() => {
                const w = workers.find((x) => x.rut === txForm.worker_rut);
                if (!w) return null;
                return (
                  <div className="rounded-lg border border-emerald-100 bg-emerald-50/50 p-3 space-y-1 text-xs">
                    <p className="font-semibold text-emerald-700 flex items-center gap-1">
                      <Wallet size={12} /> Cuenta bancaria del trabajador
                    </p>
                    <div className="grid grid-cols-3 gap-2 text-slate-600">
                      <div>
                        <span className="text-slate-400">Banco:</span> {w.bank_name || "—"}
                      </div>
                      <div>
                        <span className="text-slate-400">Tipo:</span> {w.account_type || "—"}
                      </div>
                      <div>
                        <span className="text-slate-400">Cuenta:</span>{" "}
                        {w.bank_account_number || "—"}
                      </div>
                    </div>
                    {txForm.type === "egreso" && w.base_salary != null && (
                      <p className="text-slate-500 pt-1">
                        Sueldo base: ${Number(w.base_salary).toLocaleString("es-CL")}
                      </p>
                    )}
                  </div>
                );
              })()}
            <div className="grid grid-cols-2 gap-3">
              <Input
                label="N° Factura"
                value={txForm.invoice_number}
                onChange={(e) => setTxForm({ ...txForm, invoice_number: e.target.value })}
              />
              <Select
                label="Método de pago"
                value={txForm.payment_method}
                onChange={(e) => setTxForm({ ...txForm, payment_method: e.target.value })}
              >
                {PAYMENT_METHODS.map((p) => (
                  <option key={p} value={p}>
                    {p}
                  </option>
                ))}
              </Select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">
                Adjuntar factura (PDF, PNG o JPEG — máx. 5 MB)
              </label>
              <div className="flex items-center gap-2">
                <label className="inline-flex items-center gap-1.5 px-3 py-2 text-xs font-medium text-blue-600 bg-blue-50 border border-blue-200 rounded-lg cursor-pointer hover:bg-blue-100 transition-colors">
                  <Upload size={14} /> {invoiceFile ? invoiceFile.name : "Subir archivo"}
                  <input
                    type="file"
                    accept="application/pdf,image/png,image/jpeg"
                    className="hidden"
                    onChange={(e) => {
                      const f = e.target.files?.[0] ?? null;
                      setInvoiceFile(f);
                      e.target.value = "";
                    }}
                  />
                </label>
                {invoiceFile && (
                  <button
                    type="button"
                    onClick={() => setInvoiceFile(null)}
                    className="text-xs text-red-600 hover:text-red-700 font-medium"
                  >
                    Quitar
                  </button>
                )}
              </div>
            </div>
            <Select
              label="Estado"
              value={txForm.status}
              onChange={(e) => setTxForm({ ...txForm, status: e.target.value })}
            >
              <option value="Pagado">Pagado</option>
              <option value="Pendiente">Pendiente</option>
              <option value="Anulado">Anulado</option>
            </Select>
          </>
        )}

        {mode === "supplier" && (
          <>
            <Input
              label="Nombre / Razón Social"
              required
              value={supForm.name}
              onChange={(e) => setSupForm({ ...supForm, name: e.target.value })}
            />
            <div className="grid grid-cols-2 gap-3">
              <Input
                label="RUT"
                value={supForm.rut}
                onChange={(e) => setSupForm({ ...supForm, rut: e.target.value })}
                placeholder="76.543.210-K"
              />
              <Select
                label="Categoría"
                value={supForm.category}
                onChange={(e) => setSupForm({ ...supForm, category: e.target.value })}
              >
                {SUPPLIER_CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </Select>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <Input
                label="Contacto"
                value={supForm.contact_name}
                onChange={(e) => setSupForm({ ...supForm, contact_name: e.target.value })}
              />
              <Input
                label="Teléfono"
                value={supForm.contact_phone}
                onChange={(e) => setSupForm({ ...supForm, contact_phone: e.target.value })}
              />
            </div>
            <Input
              label="Email"
              type="email"
              value={supForm.contact_email}
              onChange={(e) => setSupForm({ ...supForm, contact_email: e.target.value })}
            />
            <Input
              label="Condiciones de pago"
              value={supForm.payment_terms}
              onChange={(e) => setSupForm({ ...supForm, payment_terms: e.target.value })}
              placeholder="30 días, 50% anticipado..."
            />
            <Textarea
              label="Notas"
              rows={2}
              value={supForm.notes}
              onChange={(e) => setSupForm({ ...supForm, notes: e.target.value })}
            />
          </>
        )}

        {mode === "service" && (
          <>
            <Input
              label="Nombre del servicio"
              required
              value={svcForm.service_name}
              onChange={(e) => setSvcForm({ ...svcForm, service_name: e.target.value })}
            />
            <Select
              label="Proveedor"
              value={svcForm.supplier_id}
              onChange={(e) => setSvcForm({ ...svcForm, supplier_id: e.target.value })}
            >
              <option value="">Sin proveedor</option>
              {suppliers.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name}
                </option>
              ))}
            </Select>
            <div className="grid grid-cols-2 gap-3">
              <Select
                label="Categoría"
                value={svcForm.category}
                onChange={(e) => setSvcForm({ ...svcForm, category: e.target.value })}
              >
                {SERVICE_CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </Select>
              <Input
                label="Costo mensual ($)"
                type="number"
                value={svcForm.monthly_cost}
                onChange={(e) =>
                  setSvcForm({ ...svcForm, monthly_cost: parseInt(e.target.value, 10) || 0 })
                }
              />
            </div>
            <div className="grid grid-cols-2 gap-3">
              <Input
                label="Fecha inicio"
                type="date"
                value={svcForm.start_date}
                onChange={(e) => setSvcForm({ ...svcForm, start_date: e.target.value })}
              />
              <Input
                label="Fecha término (opcional)"
                type="date"
                value={svcForm.end_date}
                onChange={(e) => setSvcForm({ ...svcForm, end_date: e.target.value })}
              />
            </div>
            <Textarea
              label="Notas"
              rows={2}
              value={svcForm.notes}
              onChange={(e) => setSvcForm({ ...svcForm, notes: e.target.value })}
            />
          </>
        )}

        <div className="flex justify-end gap-2 pt-2 border-t border-slate-100">
          <Button type="button" variant="secondary" onClick={onClose}>
            Cancelar
          </Button>
          <Button type="submit" loading={saving}>
            Guardar
          </Button>
        </div>
      </form>
    </Modal>
  );
}
