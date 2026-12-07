import { useState } from "react";
import { supabase } from "@/lib/supabase";
import { audit } from "@/lib/audit";
import { useToast } from "@/components/Toast";
import { useConfirm } from "@/hooks/useConfirm";
import { normalizeRut } from "@/lib/rut";
import type { DeliverForm, EppDelivery, EppItem, EppStock } from "./types";
import { assertDeliveryInput, findDeliveryBlock, type QrData } from "./deliveryRules";

type ItemForm = {
  name: string;
  category: string;
  sku: string;
  size_required: boolean;
  min_stock: number;
  unit_cost: number;
  notes: string;
};
type ReturnForm = {
  delivery_id: string;
  return_condition: string;
  quantity: number;
  restocked: boolean;
  notes: string;
};
type RestockForm = { item_id: string; size_label: string; quantity: number };

const currentEmail = async () => (await supabase.auth.getUser()).data.user?.email ?? null;

export function useEppActions({
  stock,
  deliveries,
  itemNameMap,
  workerNameMap,
  canManageItems,
  loadAll,
  closeModal,
}: {
  stock: EppStock[];
  deliveries: EppDelivery[];
  itemNameMap: Map<string, string>;
  workerNameMap: Map<string, string>;
  canManageItems: boolean;
  loadAll: () => Promise<void>;
  closeModal: () => void;
}) {
  const toast = useToast();
  const { confirm } = useConfirm();
  const [delivering, setDelivering] = useState(false);
  const [qrConfirm, setQrConfirm] = useState<{ deliverForm: DeliverForm } | null>(null);
  const itemName = (id: string) => itemNameMap.get(id) ?? "EPP";

  async function saveItem(form: ItemForm) {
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
      closeModal();
      await loadAll();
    } catch (e) {
      toast.error("No se pudo crear el item", (e as Error).message);
    }
  }

  async function executeDelivery(form: DeliverForm, qr: QrData) {
    setDelivering(true);
    try {
      const rut = normalizeRut(form.worker_rut);
      assertDeliveryInput(form, qr);
      const today = new Date().toISOString().slice(0, 10);
      const block = findDeliveryBlock(form, stock, deliveries, itemName(form.item_id), today);
      if (block) {
        toast.error(block.title, block.message);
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
        delivered_by: await currentEmail(),
        confirmed_via_qr: qr.confirmed_via_qr,
        confirmed_at: qr.confirmed_via_qr ? new Date().toISOString() : null,
        confirmed_scan_rut: qr.confirmed_scan_rut,
      });
      if (delErr) {
        await supabase.rpc("epp_adjust_stock", {
          p_item_id: form.item_id,
          p_size_label: form.size_label,
          p_delta: form.quantity,
        });
        throw new Error(delErr.message);
      }
      const worker = workerNameMap.get(rut) ?? rut;
      await audit({
        action: qr.confirmed_via_qr ? "epp.delivery" : "epp.delivery_without_qr",
        entity: "epp_deliveries",
        entity_label: `${worker} — ${itemName(form.item_id)}`,
      });
      toast.success(
        "Entrega registrada",
        `${itemName(form.item_id)} entregado a ${worker}${qr.confirmed_via_qr ? " (confirmado con QR)" : ""}`,
      );
      closeModal();
      await loadAll();
    } catch (e) {
      toast.error("No se pudo registrar la entrega", (e as Error).message);
    } finally {
      setDelivering(false);
    }
  }

  function requireWorker(form: DeliverForm) {
    if (form.worker_rut) return true;
    toast.error("Selecciona un trabajador", "Debes seleccionar un trabajador antes de continuar.");
    return false;
  }

  function deliverWithQr(form: DeliverForm) {
    if (requireWorker(form)) setQrConfirm({ deliverForm: form });
  }

  async function deliverQuick(form: DeliverForm) {
    if (requireWorker(form))
      await executeDelivery(form, { confirmed_via_qr: false, confirmed_scan_rut: null });
  }

  function resolveQr(scannedRut: string | null) {
    if (!qrConfirm) return;
    void executeDelivery(qrConfirm.deliverForm, {
      confirmed_via_qr: scannedRut !== null,
      confirmed_scan_rut: scannedRut,
    });
    setQrConfirm(null);
  }

  async function registerReturn(form: ReturnForm) {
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
        received_by: await currentEmail(),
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
        entity_label: `${workerNameMap.get(delivery.worker_rut) ?? delivery.worker_rut} — ${itemName(delivery.item_id)}`,
      });
      toast.success("Devolución registrada", "EPP devuelto al inventario");
      closeModal();
      await loadAll();
    } catch (e) {
      toast.error("No se pudo registrar la devolución", (e as Error).message);
    }
  }

  async function restock(form: RestockForm) {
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
        entity_label: `${itemName(form.item_id)} — +${form.quantity}`,
      });
      toast.success("Stock reabastecido", `+${form.quantity} unidades`);
      closeModal();
      await loadAll();
    } catch (e) {
      toast.error("No se pudo reabastecer el inventario", (e as Error).message);
    }
  }

  async function deleteItem(item: EppItem) {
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

  return {
    delivering,
    qrConfirm,
    cancelQr: () => setQrConfirm(null),
    resolveQr,
    saveItem,
    deliverWithQr,
    deliverQuick,
    registerReturn,
    restock,
    deleteItem,
  };
}
