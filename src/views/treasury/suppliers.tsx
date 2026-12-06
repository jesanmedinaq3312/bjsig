import { Building2, Trash2 } from "lucide-react";
import { Badge, Card, CardHeader, EmptyState } from "@/components/ui";
import type { Supplier } from "./types";

export function SuppliersTab({
  suppliers,
  canDelete,
  onDelete,
}: {
  suppliers: Supplier[];
  canDelete: boolean;
  onDelete: (supplier: Supplier) => void;
}) {
  return (
    <Card>
      <CardHeader title="Proveedores" subtitle={`${suppliers.length} registros`} />
      {suppliers.length === 0 ? (
        <EmptyState message="Sin proveedores registrados" icon={<Building2 size={32} />} />
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                <th className="px-4 py-2.5 font-medium">Nombre</th>
                <th className="px-4 py-2.5 font-medium">RUT</th>
                <th className="px-4 py-2.5 font-medium">Categoría</th>
                <th className="px-4 py-2.5 font-medium">Contacto</th>
                <th className="px-4 py-2.5 font-medium">Teléfono</th>
                <th className="px-4 py-2.5 font-medium">Estado</th>
                <th className="px-4 py-2.5 font-medium text-right">Acciones</th>
              </tr>
            </thead>
            <tbody>
              {suppliers.map((s) => (
                <tr key={s.id} className="border-b border-slate-100 hover:bg-slate-50">
                  <td className="px-4 py-3 font-medium text-slate-800">{s.name}</td>
                  <td className="px-4 py-3 text-slate-600 font-mono text-xs">{s.rut ?? "—"}</td>
                  <td className="px-4 py-3 text-slate-600">{s.category}</td>
                  <td className="px-4 py-3 text-slate-600">{s.contact_name ?? "—"}</td>
                  <td className="px-4 py-3 text-slate-600">{s.contact_phone ?? "—"}</td>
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
                  <td className="px-4 py-3 text-right">
                    {canDelete && (
                      <button
                        onClick={() => onDelete(s)}
                        className="p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600 rounded"
                      >
                        <Trash2 size={14} />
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
