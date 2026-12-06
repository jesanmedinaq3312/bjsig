import { ExternalLink } from "lucide-react";
import { Badge, Card, CardHeader, EmptyState } from "@/components/ui";
import type { ExternalService } from "./types";

export function ServicesTab({
  services,
  supplierMap,
  monthlyServiceCost,
}: {
  services: ExternalService[];
  supplierMap: Map<string, string>;
  monthlyServiceCost: number;
}) {
  return (
    <Card>
      <CardHeader
        title="Servicios Externos"
        subtitle={`${services.length} registros · Costo mensual total: $${monthlyServiceCost.toLocaleString("es-CL")}`}
      />
      {services.length === 0 ? (
        <EmptyState
          message="Sin servicios externos registrados"
          icon={<ExternalLink size={32} />}
        />
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                <th className="px-4 py-2.5 font-medium">Servicio</th>
                <th className="px-4 py-2.5 font-medium">Proveedor</th>
                <th className="px-4 py-2.5 font-medium">Categoría</th>
                <th className="px-4 py-2.5 font-medium text-right">Costo mensual</th>
                <th className="px-4 py-2.5 font-medium">Inicio</th>
                <th className="px-4 py-2.5 font-medium">Estado</th>
              </tr>
            </thead>
            <tbody>
              {services.map((s) => (
                <tr key={s.id} className="border-b border-slate-100 hover:bg-slate-50">
                  <td className="px-4 py-3 font-medium text-slate-800">{s.service_name}</td>
                  <td className="px-4 py-3 text-slate-600">
                    {s.supplier_id ? (supplierMap.get(s.supplier_id) ?? "—") : "—"}
                  </td>
                  <td className="px-4 py-3 text-slate-600">{s.category}</td>
                  <td className="px-4 py-3 text-right font-semibold text-slate-700">
                    ${Number(s.monthly_cost).toLocaleString("es-CL")}
                  </td>
                  <td className="px-4 py-3 text-slate-600">{s.start_date}</td>
                  <td className="px-4 py-3">
                    <Badge
                      className={
                        s.is_active
                          ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                          : "bg-slate-100 text-slate-500 border-slate-200"
                      }
                    >
                      {s.is_active ? "Activo" : "Inactivo"}
                    </Badge>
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
