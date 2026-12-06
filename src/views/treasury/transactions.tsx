import { Ban, FileText, Search, Wallet } from "lucide-react";
import { Badge, Card, EmptyState } from "@/components/ui";
import type { Supplier, TreasuryTx } from "./types";

export function TransactionsTab({
  filteredTx,
  supplierMap,
  workerMap,
  canDelete,
  onViewInvoice,
  onAnnulTx,
  search,
  onSearchChange,
}: {
  filteredTx: TreasuryTx[];
  supplierMap: Map<string, string>;
  workerMap: Map<string, string>;
  canDelete: boolean;
  onViewInvoice: (tx: TreasuryTx) => void;
  onAnnulTx: (tx: TreasuryTx) => void;
  search: string;
  onSearchChange: (value: string) => void;
}) {
  return (
    <Card>
      <div className="mb-3 relative max-w-sm">
        <Search size={16} className="absolute left-3 top-2.5 text-slate-400" />
        <input
          value={search}
          onChange={(e) => onSearchChange(e.target.value)}
          placeholder="Buscar..."
          className="w-full pl-9 pr-3 py-2 text-sm border border-slate-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
        />
      </div>
      {filteredTx.length === 0 ? (
        <EmptyState message="Sin movimientos registrados" icon={<Wallet size={32} />} />
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                <th className="px-4 py-2.5 font-medium">Fecha</th>
                <th className="px-4 py-2.5 font-medium">Tipo</th>
                <th className="px-4 py-2.5 font-medium">Categoría</th>
                <th className="px-4 py-2.5 font-medium">Descripción</th>
                <th className="px-4 py-2.5 font-medium">Proveedor</th>
                <th className="px-4 py-2.5 font-medium">Trabajador</th>
                <th className="px-4 py-2.5 font-medium text-right">Monto</th>
                <th className="px-4 py-2.5 font-medium">Estado</th>
                <th className="px-4 py-2.5 font-medium text-center">Factura</th>
                <th className="px-4 py-2.5 font-medium text-right">Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredTx.map((t) => (
                <tr key={t.id} className="border-b border-slate-100 hover:bg-slate-50">
                  <td className="px-4 py-3 text-slate-600">{t.transaction_date}</td>
                  <td className="px-4 py-3">
                    <Badge
                      className={
                        t.type === "ingreso"
                          ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                          : "bg-red-50 text-red-700 border-red-200"
                      }
                    >
                      {t.type === "ingreso" ? "Ingreso" : "Egreso"}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 text-slate-600">{t.category}</td>
                  <td className="px-4 py-3 text-slate-700 max-w-xs truncate">{t.description}</td>
                  <td className="px-4 py-3 text-slate-500">
                    {t.supplier_id ? (supplierMap.get(t.supplier_id) ?? "—") : "—"}
                  </td>
                  <td className="px-4 py-3 text-slate-600">
                    {t.worker_rut ? (workerMap.get(t.worker_rut) ?? t.worker_rut) : "—"}
                  </td>
                  <td
                    className={`px-4 py-3 text-right font-semibold ${t.type === "ingreso" ? "text-emerald-700" : "text-red-700"}`}
                  >
                    ${Number(t.amount).toLocaleString("es-CL")}
                  </td>
                  <td className="px-4 py-3">
                    <Badge
                      className={
                        t.status === "Pagado"
                          ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                          : t.status === "Pendiente"
                            ? "bg-amber-50 text-amber-700 border-amber-200"
                            : "bg-slate-100 text-slate-600 border-slate-200"
                      }
                    >
                      {t.status}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 text-center">
                    {t.invoice_file_path && (
                      <button
                        onClick={() => onViewInvoice(t)}
                        className="p-1.5 text-blue-600 hover:bg-blue-50 rounded"
                        title="Ver factura"
                      >
                        <FileText size={15} />
                      </button>
                    )}
                  </td>
                  <td className="px-4 py-3 text-right">
                    {canDelete && t.status !== "Anulado" && (
                      <button
                        onClick={() => onAnnulTx(t)}
                        className="p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600 rounded"
                        title="Anular con reverso"
                      >
                        <Ban size={14} />
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </Card>
  );
}
