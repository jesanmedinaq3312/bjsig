import { ArrowUpFromLine, ChevronLeft, ChevronRight } from "lucide-react";
import { Badge, Button, Card, CardHeader, EmptyState } from "@/components/ui";
import { usePagination } from "@/hooks/usePagination";
import type { EppReturn } from "./types";

export function ReturnsTab({
  returns,
  canReturn,
  itemNameMap,
  workerNameMap,
  onRegisterReturn,
}: {
  returns: EppReturn[];
  canReturn: boolean;
  itemNameMap: Map<string, string>;
  workerNameMap: Map<string, string>;
  onRegisterReturn: () => void;
}) {
  const { page, totalPages, pageItems, setPage, total } = usePagination(returns, 50);
  return (
    <Card>
      <CardHeader title="Devoluciones de EPP" subtitle={`${returns.length} registros`} />
      {canReturn && (
        <div className="flex justify-end mb-3">
          <Button size="sm" onClick={onRegisterReturn}>
            <ArrowUpFromLine size={15} /> Registrar Devolución
          </Button>
        </div>
      )}
      {returns.length === 0 ? (
        <EmptyState message="Sin devoluciones registradas" icon={<ArrowUpFromLine size={32} />} />
      ) : (
        <>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                  <th className="px-4 py-2.5 font-medium">Fecha</th>
                  <th className="px-4 py-2.5 font-medium">Trabajador</th>
                  <th className="px-4 py-2.5 font-medium">Item</th>
                  <th className="px-4 py-2.5 font-medium text-center">Cant.</th>
                  <th className="px-4 py-2.5 font-medium">Condición</th>
                  <th className="px-4 py-2.5 font-medium">Reingresado</th>
                </tr>
              </thead>
              <tbody>
                {pageItems.map((r) => (
                  <tr key={r.id} className="border-b border-slate-100 hover:bg-slate-50">
                    <td className="px-4 py-3 text-slate-600">{r.return_date}</td>
                    <td className="px-4 py-3 font-medium text-slate-800">
                      {workerNameMap.get(r.worker_rut) ?? r.worker_rut}
                    </td>
                    <td className="px-4 py-3 text-slate-600">
                      {itemNameMap.get(r.item_id) ?? "—"}
                    </td>
                    <td className="px-4 py-3 text-center text-slate-600">{r.quantity}</td>
                    <td className="px-4 py-3">
                      <Badge
                        className={
                          r.return_condition === "Bueno"
                            ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                            : r.return_condition === "Perdido"
                              ? "bg-red-50 text-red-700 border-red-200"
                              : "bg-amber-50 text-amber-700 border-amber-200"
                        }
                      >
                        {r.return_condition}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-slate-600">{r.restocked ? "Sí" : "No"}</td>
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
