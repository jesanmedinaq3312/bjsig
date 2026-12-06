import { useState, useMemo } from "react";
import {
  Plus,
  Package,
  ArrowDownToLine,
  ArrowUpFromLine,
  AlertTriangle,
  History,
  HardHat,
  QrCode,
} from "lucide-react";
import { Card, CardHeader, Button, Badge, EmptyState, Spinner } from "@/components/ui";
import { supabase } from "@/lib/supabase";
import { audit } from "@/lib/audit";
import { useToast } from "@/components/Toast";
import { useConfirm } from "@/hooks/useConfirm";
import { normalizeRut } from "@/lib/rut";
import { EppQrConfirm } from "@/components/EppQrConfirm";
import type { AppData } from "@/hooks/useAppData";
import {
  type EppItem,
  type Tab,
  type ModalMode,
  type DeliverForm,
  normalizeSize,
} from "./epp-warehouse/types";
import { EppModal } from "./epp-warehouse/EppModal";
import { QuickDeliverForm } from "./epp-warehouse/QuickDeliverForm";
import { TerrainEppTab } from "./epp-warehouse/TerrainEppTab";
import { InventoryTab } from "./epp-warehouse/InventoryTab";
import { HistoryTab } from "./epp-warehouse/HistoryTab";
import { ReturnsTab } from "./epp-warehouse/ReturnsTab";
import { useEppWarehouseData } from "./epp-warehouse/useEppWarehouseData";

export function EppWarehouseView({
  data,
  userRole,
  permissions,
}: {
  data: AppData;
  userRole: string;
  permissions?: Record<string, boolean>;
}) {
  const { workers } = data;
  const unrestricted = userRole === "superadmin" || userRole === "developer";
  const canDeliver = unrestricted || permissions?.["can_epp_deliver"] === true;
  const canReturn = unrestricted || permissions?.["can_epp_return"] === true;
  const canManageStock = unrestricted || permissions?.["can_epp_manage_stock"] === true;
  const canManageItems = unrestricted || permissions?.["can_epp_manage_items"] === true;
  const canDeleteEpp = unrestricted || permissions?.["can_delete_epp"] === true;
  const isBodeguero =
    !unrestricted && (canDeliver || canReturn) && !canManageItems && !canManageStock;
  const [tab, setTab] = useState<Tab>("stock");
  const { items, stock, deliveries, returns, loading, loadAll } = useEppWarehouseData();
  const [modalOpen, setModalOpen] = useState(false);
  const [modalMode, setModalMode] = useState<ModalMode>("item");
  const [qrConfirm, setQrConfirm] = useState<{ deliverForm: DeliverForm } | null>(null);
  const [delivering, setDelivering] = useState(false);
  const toast = useToast();
  const { confirm } = useConfirm();

  const itemNameMap = useMemo(() => new Map(items.map((i) => [i.id, i.name])), [items]);
  const workerNameMap = useMemo(() => new Map(workers.map((w) => [w.rut, w.full_name])), [workers]);

  const lowStockCount = useMemo(
    () => stock.filter((s) => s.quantity <= s.min_quantity).length,
    [stock],
  );

  function openModal(mode: ModalMode) {
    setModalMode(mode);
    setModalOpen(true);
  }

  async function handleSaveItem(form: {
    name: string;
    category: string;
    sku: string;
    size_required: boolean;
    min_stock: number;
    unit_cost: number;
    notes: string;
  }) {
    try {
      const { error } = await supabase.from("epp_items").insert({
        name: form.name,
        category: form.category,
        sku: form.sku || null,
        size_required: form.size_required,
        min_stock: form.min_stock,
        unit_cost: form.unit_cost,
        notes: form.notes || null,
      });
      if (error) throw new Error(error.message);
      await audit({ action: "epp.item.create", entity: "epp_items", entity_label: form.name });
      toast.success("Item creado", form.name);
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("No se pudo crear el item", (e as Error).message);
    }
  }

  async function executeDelivery(
    form: DeliverForm,
    qrData: { confirmed_via_qr: boolean; confirmed_scan_rut: string | null },
  ) {
    setDelivering(true);
    try {
      const rut = normalizeRut(form.worker_rut);
      if (!Number.isInteger(form.quantity) || form.quantity <= 0) {
        throw new Error("La cantidad a entregar debe ser un número entero mayor que cero.");
      }
      if (
        qrData.confirmed_via_qr &&
        (!qrData.confirmed_scan_rut || normalizeRut(qrData.confirmed_scan_rut) !== rut)
      ) {
        throw new Error(
          "El QR no corresponde al trabajador seleccionado. Verifica la identidad e intenta nuevamente.",
        );
      }
      const stockRow = stock.find(
        (s) =>
          s.item_id === form.item_id &&
          normalizeSize(s.size_label) === normalizeSize(form.size_label),
      );
      if (stockRow && stockRow.quantity < form.quantity) {
        toast.error(
          "Stock insuficiente",
          `Solo hay ${stockRow.quantity} unidades disponibles de ${itemNameMap.get(form.item_id) ?? "EPP"} (talla ${form.size_label}). No se puede entregar ${form.quantity}.`,
        );
        setDelivering(false);
        return;
      }
      if (!stockRow) {
        toast.error(
          "Sin stock registrado",
          `No hay stock registrado para ${itemNameMap.get(form.item_id) ?? "EPP"} (talla ${form.size_label}). No se puede entregar un item sin inventario.`,
        );
        setDelivering(false);
        return;
      }
      const today = new Date().toISOString().slice(0, 10);
      const duplicates = deliveries.filter(
        (d) =>
          d.worker_rut === rut &&
          d.item_id === form.item_id &&
          d.size_label === form.size_label &&
          d.delivery_date === today,
      );
      if (duplicates.length > 0) {
        const dupInfo = duplicates
          .map((d) => `${d.quantity}u${d.confirmed_via_qr ? " (QR)" : ""}`)
          .join(", ");
        toast.error(
          "Entrega duplicada detectada",
          `Este trabajador ya recibio ${itemNameMap.get(form.item_id) ?? "EPP"} (talla ${form.size_label}) hoy: ${dupInfo}. Verifica si es necesario o usa una justificacion valida.`,
        );
        setDelivering(false);
        return;
      }
      const { data: newQty, error: stockErr } = await supabase.rpc("epp_adjust_stock", {
        p_item_id: form.item_id,
        p_size_label: form.size_label,
        p_delta: -form.quantity,
      });
      if (stockErr) throw new Error(stockErr.message);
      if (newQty === null)
        throw new Error("No se encontro el registro de stock para este item y talla.");
      if (newQty === -1) throw new Error("Stock insuficiente en la base de datos.");
      const { error: delErr } = await supabase.from("epp_deliveries").insert({
        worker_rut: rut,
        item_id: form.item_id,
        size_label: form.size_label,
        quantity: form.quantity,
        justification: form.justification,
        condition: form.condition,
        notes: form.notes || null,
        delivered_by: (await supabase.auth.getUser()).data.user?.email ?? null,
        confirmed_via_qr: qrData.confirmed_via_qr,
        confirmed_at: qrData.confirmed_via_qr ? new Date().toISOString() : null,
        confirmed_scan_rut: qrData.confirmed_scan_rut,
      });
      if (delErr) {
        await supabase.rpc("epp_adjust_stock", {
          p_item_id: form.item_id,
          p_size_label: form.size_label,
          p_delta: form.quantity,
        });
        throw new Error(delErr.message);
      }
      const action = qrData.confirmed_via_qr ? "epp.delivery" : "epp.delivery_without_qr";
      await audit({
        action,
        entity: "epp_deliveries",
        entity_label: `${workerNameMap.get(rut) ?? rut} — ${itemNameMap.get(form.item_id) ?? "EPP"}`,
      });
      toast.success(
        "Entrega registrada",
        `${itemNameMap.get(form.item_id) ?? "EPP"} entregado a ${workerNameMap.get(rut) ?? rut}${qrData.confirmed_via_qr ? " (confirmado con QR)" : ""}`,
      );
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("No se pudo registrar la entrega", (e as Error).message);
    } finally {
      setDelivering(false);
    }
  }

  async function handleDeliver(form: DeliverForm) {
    if (!form.worker_rut) {
      toast.error(
        "Selecciona un trabajador",
        "Debes seleccionar un trabajador antes de continuar.",
      );
      return;
    }
    setQrConfirm({ deliverForm: form });
  }

  async function handleQuickDeliver(form: DeliverForm) {
    if (!form.worker_rut) {
      toast.error(
        "Selecciona un trabajador",
        "Debes seleccionar un trabajador antes de continuar.",
      );
      return;
    }
    await executeDelivery(form, { confirmed_via_qr: false, confirmed_scan_rut: null });
  }

  function handleQrConfirmed(scannedRut: string) {
    if (!qrConfirm) return;
    void executeDelivery(qrConfirm.deliverForm, {
      confirmed_via_qr: true,
      confirmed_scan_rut: scannedRut,
    });
    setQrConfirm(null);
  }

  function handleQrSkip() {
    if (!qrConfirm) return;
    void executeDelivery(qrConfirm.deliverForm, {
      confirmed_via_qr: false,
      confirmed_scan_rut: null,
    });
    setQrConfirm(null);
  }

  async function handleReturn(form: {
    delivery_id: string;
    return_condition: string;
    quantity: number;
    restocked: boolean;
    notes: string;
  }) {
    try {
      const delivery = deliveries.find((d) => d.id === form.delivery_id);
      if (!delivery) throw new Error("Entrega no encontrada");
      if (
        !Number.isInteger(form.quantity) ||
        form.quantity <= 0 ||
        form.quantity > delivery.quantity
      ) {
        throw new Error(
          "La cantidad devuelta debe ser un número entero mayor que cero y no superar la cantidad entregada.",
        );
      }
      const { error } = await supabase.from("epp_returns").insert({
        delivery_id: form.delivery_id,
        worker_rut: delivery.worker_rut,
        item_id: delivery.item_id,
        quantity: form.quantity,
        return_condition: form.return_condition,
        restocked: form.restocked,
        notes: form.notes || null,
        received_by: (await supabase.auth.getUser()).data.user?.email ?? null,
      });
      if (error) throw new Error(error.message);
      if (form.restocked) {
        const { error: stockErr } = await supabase.rpc("epp_adjust_stock", {
          p_item_id: delivery.item_id,
          p_size_label: delivery.size_label,
          p_delta: form.quantity,
        });
        if (stockErr) throw new Error(stockErr.message);
      }
      await audit({
        action: "epp.return",
        entity: "epp_returns",
        entity_label: `${workerNameMap.get(delivery.worker_rut) ?? delivery.worker_rut} — ${itemNameMap.get(delivery.item_id) ?? "EPP"}`,
      });
      toast.success("Devolución registrada", "EPP devuelto al inventario");
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("No se pudo registrar la devolución", (e as Error).message);
    }
  }

  async function handleRestock(form: { item_id: string; size_label: string; quantity: number }) {
    if (!form.item_id) {
      toast.error("Selecciona un item", "Debes seleccionar un item antes de reabastecer.");
      return;
    }
    if (form.quantity <= 0) {
      toast.error("Cantidad inválida", "La cantidad a agregar debe ser mayor que cero.");
      return;
    }
    try {
      const { data: newQty, error: rpcErr } = await supabase.rpc("epp_adjust_stock", {
        p_item_id: form.item_id,
        p_size_label: form.size_label,
        p_delta: form.quantity,
      });
      if (rpcErr) throw new Error(rpcErr.message);
      if (newQty === null) {
        const { error } = await supabase.from("epp_stock").insert({
          item_id: form.item_id,
          size_label: form.size_label,
          quantity: form.quantity,
          min_quantity: 0,
          last_restocked: new Date().toISOString(),
        });
        if (error) throw new Error(error.message);
      }
      await audit({
        action: "epp.restock",
        entity: "epp_stock",
        entity_label: `${itemNameMap.get(form.item_id) ?? "EPP"} — +${form.quantity}`,
      });
      toast.success("Stock reabastecido", `+${form.quantity} unidades`);
      setModalOpen(false);
      await loadAll();
    } catch (e) {
      toast.error("No se pudo reabastecer el inventario", (e as Error).message);
    }
  }

  async function handleDeleteItem(item: EppItem) {
    if (!canManageItems) {
      toast.error("Sin permisos", "Solo los administradores pueden eliminar items de bodega.");
      return;
    }
    const ok = await confirm({
      title: "Eliminar item",
      message: `Se eliminará ${item.name} y su stock asociado.`,
      confirmText: "Eliminar",
      type: "danger",
    });
    if (!ok) return;
    try {
      const { error } = await supabase.from("epp_items").delete().eq("id", item.id);
      if (error) throw new Error(error.message);
      toast.success("Item eliminado", item.name);
      await loadAll();
    } catch (e) {
      toast.error("No se pudo eliminar el item", (e as Error).message);
    }
  }

  if (loading) return <Spinner />;

  const tabs: { key: Tab; label: string; icon: typeof Package }[] = [
    { key: "stock", label: "Inventario", icon: Package },
    { key: "deliver", label: "Entregar EPP", icon: ArrowDownToLine },
    { key: "returns", label: "Devoluciones", icon: ArrowUpFromLine },
    { key: "history", label: "Historial", icon: History },
    { key: "terrain", label: "Terreno (DS 594)", icon: HardHat },
  ];

  return (
    <div className="space-y-5">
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
          {(canManageStock || canManageItems || canDeliver) && (
            <>
              {canManageStock && (
                <Button variant="outline" size="sm" onClick={() => openModal("restock")}>
                  <Plus size={15} /> Reabastecer
                </Button>
              )}
              {canManageItems && (
                <Button variant="outline" size="sm" onClick={() => openModal("item")}>
                  <Package size={15} /> Nuevo Item
                </Button>
              )}
            </>
          )}
        </div>
      </div>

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

      {tab === "stock" && (
        <InventoryTab
          items={items}
          stock={stock}
          canManageItems={canManageItems}
          canDeleteEpp={canDeleteEpp}
          onDeleteItem={handleDeleteItem}
        />
      )}

      {tab === "deliver" && (
        <Card>
          <CardHeader
            title="Entregar EPP a Trabajador"
            subtitle="Selecciona el trabajador y el equipo a entregar"
          />
          {canDeliver ? (
            <div className="p-4 space-y-4">
              <div className="flex items-center gap-2 p-3 rounded-lg bg-blue-50 border border-blue-100">
                <QrCode size={16} className="text-blue-600 shrink-0" />
                <p className="text-xs text-blue-700">
                  Usa <strong>Confirmar con QR</strong> para validar la identidad escaneando la
                  tarjeta del trabajador, o <strong>Registro rapido</strong> para entregar
                  directamente como excepcion auditada.
                </p>
              </div>
              <QuickDeliverForm
                workers={workers}
                items={items}
                stock={stock}
                deliveries={deliveries}
                delivering={delivering}
                onDeliverQr={handleDeliver}
                onDeliverQuick={handleQuickDeliver}
              />
            </div>
          ) : (
            <EmptyState
              message="No tienes permisos para entregar EPP"
              icon={<ArrowDownToLine size={32} />}
            />
          )}
        </Card>
      )}

      {tab === "history" && (
        <HistoryTab
          deliveries={deliveries}
          itemNameMap={itemNameMap}
          workerNameMap={workerNameMap}
        />
      )}

      {tab === "returns" && (
        <ReturnsTab
          returns={returns}
          canReturn={canReturn}
          itemNameMap={itemNameMap}
          workerNameMap={workerNameMap}
          onRegisterReturn={() => openModal("return")}
        />
      )}

      {tab === "terrain" && (
        <TerrainEppTab data={data} canDeliver={canDeliver} canDeleteEpp={canDeleteEpp} />
      )}

      {modalOpen && (
        <EppModal
          mode={modalMode}
          items={items}
          workers={workers}
          deliveries={deliveries}
          stock={stock}
          onClose={() => setModalOpen(false)}
          onSaveItem={handleSaveItem}
          onReturn={handleReturn}
          onRestock={handleRestock}
          delivering={delivering}
        />
      )}

      {qrConfirm && (
        <EppQrConfirm
          expectedRut={qrConfirm.deliverForm.worker_rut}
          workerName={
            workerNameMap.get(normalizeRut(qrConfirm.deliverForm.worker_rut)) ??
            qrConfirm.deliverForm.worker_rut
          }
          onConfirm={handleQrConfirmed}
          onSkip={handleQrSkip}
          onClose={() => setQrConfirm(null)}
        />
      )}
    </div>
  );
}
