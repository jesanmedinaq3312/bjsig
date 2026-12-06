import { useMemo, useState } from "react";
import {
  ChevronLeft,
  ChevronRight,
  FileSpreadsheet,
  FileText,
  Package,
  Search,
  Trash2,
} from "lucide-react";
import { Badge, Button, Card, CardHeader, EmptyState } from "@/components/ui";
import { ExportService } from "@/lib/export";
import { ExportPdf } from "@/lib/exportPdf";
import { usePagination } from "@/hooks/usePagination";
import type { EppItem, EppStock } from "./types";

export function InventoryTab({
  items,
  stock,
  canManageItems,
  canDeleteEpp,
  onDeleteItem,
}: {
  items: EppItem[];
  stock: EppStock[];
  canManageItems: boolean;
  canDeleteEpp: boolean;
  onDeleteItem: (item: EppItem) => void;
}) {
  const [search, setSearch] = useState("");
  const filteredItems = useMemo(() => {
    const q = search.toLowerCase().trim();
    if (!q) return items;
    return items.filter(
      (i) =>
        i.name.toLowerCase().includes(q) ||
        i.category.toLowerCase().includes(q) ||
        (i.sku ?? "").toLowerCase().includes(q),
    );
  }, [items, search]);
  const {
    page: stockPage,
    totalPages: stockTotalPages,
    pageItems: stockPageItems,
    setPage: setStockPage,
    total: stockTotal,
  } = usePagination(filteredItems, 50);

  function exportInventoryExcel() {
    ExportService.toExcel(
      items.map((item) => {
        const itemStock = stock.filter((s) => s.item_id === item.id);
        const totalQty = itemStock.reduce((sum, s) => sum + s.quantity, 0);
        return {
          Item: item.name,
          Categoria: item.category,
          SKU: item.sku ?? "",
          "Stock Total": totalQty,
          "Stock Minimo": item.min_stock,
          "Costo Unitario": item.unit_cost,
          Tallas: itemStock.map((s) => `${s.size_label}: ${s.quantity}`).join(", ") || "Sin stock",
          Estado: totalQty <= item.min_stock ? "Bajo minimo" : "OK",
        };
      }),
      "Inventario EPP",
      "inventario_epp",
    );
  }

  function exportInventoryPdf() {
    const body = items.map((item) => {
      const itemStock = stock.filter((s) => s.item_id === item.id);
      const totalQty = itemStock.reduce((sum, s) => sum + s.quantity, 0);
      return [
        item.name,
        item.category,
        item.sku ?? "",
        String(totalQty),
        String(item.min_stock),
        item.unit_cost.toLocaleString("es-CL"),
        itemStock.map((s) => `${s.size_label}: ${s.quantity}`).join(", ") || "Sin stock",
        totalQty <= item.min_stock ? "Bajo minimo" : "OK",
      ];
    });
    ExportPdf.toPdf(
      "Inventario de EPP",
      ["Item", "Categoria", "SKU", "Stock Total", "Minimo", "Costo Unit.", "Tallas", "Estado"],
      body,
      "inventario_epp",
      "Listado completo de items y stock",
    );
  }

  return (
    <Card>
      <CardHeader title="Inventario de EPP" subtitle={`${filteredItems.length} items`} />
      <div className="flex flex-wrap items-center gap-2 mb-3">
        <div className="relative max-w-sm flex-1 min-w-[180px]">
          <Search size={16} className="absolute left-3 top-2.5 text-slate-400" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar item..."
            className="w-full pl-9 pr-3 py-2 text-sm border border-slate-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
          />
        </div>
        <div className="flex gap-2 ml-auto">
          <Button
            variant="outline"
            size="sm"
            onClick={exportInventoryExcel}
            disabled={items.length === 0}
          >
            <FileSpreadsheet size={15} /> Excel
          </Button>
          <Button
            variant="outline"
            size="sm"
            onClick={exportInventoryPdf}
            disabled={items.length === 0}
          >
            <FileText size={15} /> PDF
          </Button>
        </div>
      </div>
      {filteredItems.length === 0 ? (
        <EmptyState message="No hay items de EPP registrados" icon={<Package size={32} />} />
      ) : (
        <>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="border-b border-slate-200 bg-slate-50 text-left text-xs text-slate-500 uppercase">
                  <th className="px-4 py-2.5 font-medium">Item</th>
                  <th className="px-4 py-2.5 font-medium">Categoría</th>
                  <th className="px-4 py-2.5 font-medium">SKU</th>
                  <th className="px-4 py-2.5 font-medium">Talla</th>
                  <th className="px-4 py-2.5 font-medium text-center">Stock</th>
                  <th className="px-4 py-2.5 font-medium text-center">Mínimo</th>
                  <th className="px-4 py-2.5 font-medium">Costo Unit.</th>
                  <th className="px-4 py-2.5 font-medium text-right">Acciones</th>
                </tr>
              </thead>
              <tbody>
                {stockPageItems.map((item) => {
                  const itemStock = stock.filter((s) => s.item_id === item.id);
                  const action =
                    canManageItems && canDeleteEpp ? (
                      <button
                        onClick={() => onDeleteItem(item)}
                        className="p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600 rounded"
                        title="Eliminar item"
                      >
                        <Trash2 size={14} />
                      </button>
                    ) : (
                      <span className="text-xs text-slate-300" title="Sin permiso de eliminación">
                        —
                      </span>
                    );
                  if (itemStock.length === 0)
                    return (
                      <tr key={item.id} className="border-b border-slate-100">
                        <td className="px-4 py-3 font-medium text-slate-800">{item.name}</td>
                        <td className="px-4 py-3 text-slate-600">{item.category}</td>
                        <td className="px-4 py-3 text-slate-400 font-mono text-xs">
                          {item.sku ?? "—"}
                        </td>
                        <td className="px-4 py-3 text-slate-400">—</td>
                        <td className="px-4 py-3 text-center">
                          <Badge className="bg-red-50 text-red-700 border-red-200">Sin stock</Badge>
                        </td>
                        <td className="px-4 py-3 text-center text-slate-400">{item.min_stock}</td>
                        <td className="px-4 py-3 text-slate-600">
                          ${item.unit_cost.toLocaleString("es-CL")}
                        </td>
                        <td className="px-4 py-3 text-right">{action}</td>
                      </tr>
                    );
                  return itemStock.map((s) => {
                    const isLow = s.quantity <= s.min_quantity;
                    return (
                      <tr
                        key={`${item.id}-${s.id}`}
                        className="border-b border-slate-100 hover:bg-slate-50"
                      >
                        <td className="px-4 py-3 font-medium text-slate-800">{item.name}</td>
                        <td className="px-4 py-3 text-slate-600">{item.category}</td>
                        <td className="px-4 py-3 text-slate-400 font-mono text-xs">
                          {item.sku ?? "—"}
                        </td>
                        <td className="px-4 py-3 text-slate-600">{s.size_label}</td>
                        <td className="px-4 py-3 text-center">
                          <Badge
                            className={
                              isLow
                                ? "bg-red-50 text-red-700 border-red-200"
                                : "bg-emerald-50 text-emerald-700 border-emerald-200"
                            }
                          >
                            {s.quantity}
                          </Badge>
                        </td>
                        <td className="px-4 py-3 text-center text-slate-400">{s.min_quantity}</td>
                        <td className="px-4 py-3 text-slate-600">
                          ${item.unit_cost.toLocaleString("es-CL")}
                        </td>
                        <td className="px-4 py-3 text-right">{action}</td>
                      </tr>
                    );
                  });
                })}
              </tbody>
            </table>
          </div>
          {stockTotalPages > 1 && (
            <div className="flex items-center justify-between px-5 py-3 border-t border-slate-100">
              <span className="text-xs text-slate-500">
                Página {stockPage} de {stockTotalPages} · {stockTotal} items
              </span>
              <div className="flex items-center gap-1">
                <button
                  onClick={() => setStockPage(Math.max(1, stockPage - 1))}
                  disabled={stockPage === 1}
                  className="p-1.5 rounded-lg border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <ChevronLeft size={16} />
                </button>
                <span className="px-3 text-xs font-medium text-slate-700">
                  {stockPage} / {stockTotalPages}
                </span>
                <button
                  onClick={() => setStockPage(Math.min(stockTotalPages, stockPage + 1))}
                  disabled={stockPage === stockTotalPages}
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
