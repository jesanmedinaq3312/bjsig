import { AlertTriangle, CheckCircle2, ChevronLeft, ChevronRight, History } from "lucide-react";
import { Badge, Card, CardHeader, EmptyState } from "@/components/ui";
import { usePagination } from "@/hooks/usePagination";
import type { EppDelivery } from "./types";

export function HistoryTab({
  deliveries,
  itemNameMap,
  workerNameMap,
}: {
  deliveries: EppDelivery[];
  itemNameMap: Map<string, string>;
  workerNameMap: Map<string, string>;
}) {
  const { page, totalPages, pageItems, setPage, total } = usePagination(deliveries, 50);
  return (
    <Card>
      <CardHeader title="Historial de Entregas" subtitle={`${deliveries.length} registros`} />
      {deliveries.length === 0 ? (
        <EmptyState message="Sin entregas registradas" icon={<History size={32} />} />
      ) : (
        <>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                  <th className="px-4 py-2.5 font-medium">Fecha</th>
                  <th className="px-4 py-2.5 font-medium">Trabajador</th>
                  <th className="px-4 py-2.5 font-medium">Item</th>
                  <th className="px-4 py-2.5 font-medium">Talla</th>
                  <th className="px-4 py-2.5 font-medium text-center">Cant.</th>
                  <th className="px-4 py-2.5 font-medium">Condición</th>
                  <th className="px-4 py-2.5 font-medium text-center">QR</th>
                  <th className="px-4 py-2.5 font-medium">Justificación</th>
                </tr>
              </thead>
              <tbody>
                {pageItems.map((d) => (
                  <tr key={d.id} className="border-b border-slate-100 hover:bg-slate-50">
                    <td className="px-4 py-3 text-slate-600">{d.delivery_date}</td>
                    <td className="px-4 py-3 font-medium text-slate-800">
                      {workerNameMap.get(d.worker_rut) ?? d.worker_rut}
                    </td>
                    <td className="px-4 py-3 text-slate-600">
                      {itemNameMap.get(d.item_id) ?? "—"}
                    </td>
                    <td className="px-4 py-3 text-slate-600">{d.size_label}</td>
                    <td className="px-4 py-3 text-center text-slate-600">{d.quantity}</td>
                    <td className="px-4 py-3">
                      <Badge className="bg-blue-50 text-blue-700 border-blue-200">
                        {d.condition}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-center">
                      {d.confirmed_via_qr ? (
                        <span
                          title="Confirmado con QR"
                          className="inline-flex items-center justify-center"
                        >
                          <CheckCircle2 size={16} className="text-emerald-600" />
                        </span>
                      ) : (
                        <span
                          title="Sin confirmacion QR"
                          className="inline-flex items-center justify-center"
                        >
                          <AlertTriangle size={16} className="text-amber-500" />
                        </span>
                      )}
                    </td>
                    <td className="px-4 py-3 text-slate-500 text-xs max-w-xs truncate">
                      {d.justification}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {totalPages > 1 && (
            <div className="flex items-center justify-between px-5 py-3 border-t border-slate-100">
              <span className="text-xs text-slate-500">
                Página {page} de {totalPages} · {total} registros
              </span>
              <div className="flex items-center gap-1">
                <button
                  onClick={() => setPage(Math.max(1, page - 1))}
                  disabled={page === 1}
                  className="p-1.5 rounded-lg border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <ChevronLeft size={16} />
                </button>
                <span className="px-3 text-xs font-medium text-slate-700">
                  {page} / {totalPages}
                </span>
                <button
                  onClick={() => setPage(Math.min(totalPages, page + 1))}
                  disabled={page === totalPages}
                  className="p-1.5 rounded-lg border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <ChevronRight size={16} />
                </button>
              </div>
            </div>
          )}
        </>
      )}
    </Card>
  );
}
