import {
  Plus,
  Package,
  ArrowDownToLine,
  ArrowUpFromLine,
  AlertTriangle,
  History,
  HardHat,
} from "lucide-react";
import { Button, Badge } from "@/components/ui";
import type { ModalMode, Tab } from "./types";

const TABS: { key: Tab; label: string; icon: typeof Package }[] = [
  { key: "stock", label: "Inventario", icon: Package },
  { key: "deliver", label: "Entregar EPP", icon: ArrowDownToLine },
  { key: "returns", label: "Devoluciones", icon: ArrowUpFromLine },
  { key: "history", label: "Historial", icon: History },
  { key: "terrain", label: "Terreno (DS 594)", icon: HardHat },
];

export function WarehouseToolbar({
  lowStockCount,
  isBodeguero,
  canManageStock,
  canManageItems,
  onOpenModal,
}: {
  lowStockCount: number;
  isBodeguero: boolean;
  canManageStock: boolean;
  canManageItems: boolean;
  onOpenModal: (mode: ModalMode) => void;
}) {
  return (
    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
      <div className="flex items-center gap-2">
        {lowStockCount > 0 && (
          <Badge className="bg-red-50 text-red-700 border-red-200">
            <AlertTriangle size={12} className="mr-1" /> {lowStockCount} bajo mínimo
          </Badge>
        )}
        {isBodeguero && (
          <Badge className="bg-blue-50 text-blue-700 border-blue-200">
            <HardHat size={12} className="mr-1" /> Modo Bodeguero
          </Badge>
        )}
      </div>
      <div className="flex gap-2">
        {canManageStock && (
          <Button variant="outline" size="sm" onClick={() => onOpenModal("restock")}>
            <Plus size={15} /> Reabastecer
          </Button>
        )}
        {canManageItems && (
          <Button variant="outline" size="sm" onClick={() => onOpenModal("item")}>
            <Package size={15} /> Nuevo Item
          </Button>
        )}
      </div>
    </div>
  );
}

export function WarehouseTabs({ tab, onChange }: { tab: Tab; onChange: (tab: Tab) => void }) {
  return (
    <div className="flex gap-1 border-b border-slate-200">
      {TABS.map(({ key, label, icon: Icon }) => (
        <button
          key={key}
          onClick={() => onChange(key)}
          className={`px-4 py-2 text-sm font-medium border-b-2 transition-colors ${tab === key ? "border-blue-600 text-blue-600" : "border-transparent text-slate-500 hover:text-slate-700"}`}
        >
          <Icon size={14} className="inline mr-1.5" />
          {label}
        </button>
      ))}
    </div>
  );
}
