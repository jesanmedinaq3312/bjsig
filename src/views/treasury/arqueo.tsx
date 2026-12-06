import { FileSpreadsheet, Scale } from "lucide-react";
import { Button, Card, CardHeader, EmptyState } from "@/components/ui";
import type { ArqueoRow } from "@/lib/finance";
import { formatCurrency, monthLabel } from "./helpers";

export function ArqueoTab({ arqueo, onExport }: { arqueo: ArqueoRow[]; onExport: () => void }) {
  return (
    <Card>
      <CardHeader
        title="Arqueo mensual"
        subtitle="Saldo inicial, movimientos pagados y saldo final por mes"
      />
      <div className="flex justify-end mb-2">
        <Button variant="outline" size="sm" onClick={onExport} disabled={arqueo.length === 0}>
          <FileSpreadsheet size={15} /> Excel
        </Button>
      </div>
      {arqueo.length === 0 ? (
        <EmptyState message="Sin movimientos pagados en el período" icon={<Scale size={32} />} />
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                <th className="px-4 py-2.5 font-medium">Mes</th>
                <th className="px-4 py-2.5 font-medium text-right">Saldo inicial</th>
                <th className="px-4 py-2.5 font-medium text-right">Ingresos</th>
                <th className="px-4 py-2.5 font-medium text-right">Egresos</th>
                <th className="px-4 py-2.5 font-medium text-right">Saldo final</th>
                <th className="px-4 py-2.5 font-medium text-right">Movimientos</th>
              </tr>
            </thead>
            <tbody>
              {arqueo.map((r) => (
                <tr key={r.month} className="border-b border-slate-100 hover:bg-slate-50">
                  <td className="px-4 py-3 font-medium text-slate-700">{monthLabel(r.month)}</td>
                  <td className="px-4 py-3 text-right text-slate-600">
                    {formatCurrency(r.saldoInicial)}
                  </td>
                  <td className="px-4 py-3 text-right text-emerald-700">
                    {formatCurrency(r.ingresos)}
                  </td>
                  <td className="px-4 py-3 text-right text-red-700">{formatCurrency(r.egresos)}</td>
                  <td
                    className={`px-4 py-3 text-right font-semibold ${r.saldoFinal >= 0 ? "text-blue-700" : "text-red-700"}`}
                  >
                    {formatCurrency(r.saldoFinal)}
                  </td>
                  <td className="px-4 py-3 text-right text-slate-500">{r.movimientos}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </Card>
  );
}
