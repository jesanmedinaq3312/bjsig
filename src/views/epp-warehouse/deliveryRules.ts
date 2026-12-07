import { normalizeRut } from "@/lib/rut";
import { type DeliverForm, normalizeSize } from "./types";

type StockLike = { item_id: string; size_label: string; quantity: number };
type DeliveryLike = {
  worker_rut: string;
  item_id: string;
  size_label: string;
  delivery_date: string;
  quantity: number;
  confirmed_via_qr: boolean | null;
};

export type QrData = { confirmed_via_qr: boolean; confirmed_scan_rut: string | null };

/** Hard failures: reported as "No se pudo registrar la entrega". */
export function assertDeliveryInput(form: DeliverForm, qr: QrData): void {
  const rut = normalizeRut(form.worker_rut);
  if (!Number.isInteger(form.quantity) || form.quantity <= 0) {
    throw new Error("La cantidad a entregar debe ser un número entero mayor que cero.");
  }
  if (
    qr.confirmed_via_qr &&
    (!qr.confirmed_scan_rut || normalizeRut(qr.confirmed_scan_rut) !== rut)
  ) {
    throw new Error(
      "El QR no corresponde al trabajador seleccionado. Verifica la identidad e intenta nuevamente.",
    );
  }
}

/** Soft blocks: shown with their own toast title, delivery is not attempted. */
export function findDeliveryBlock(
  form: DeliverForm,
  stock: StockLike[],
  deliveries: DeliveryLike[],
  itemName: string,
  today: string,
): { title: string; message: string } | null {
  const rut = normalizeRut(form.worker_rut);
  const stockRow = stock.find(
    (s) =>
      s.item_id === form.item_id && normalizeSize(s.size_label) === normalizeSize(form.size_label),
  );
  if (stockRow && stockRow.quantity < form.quantity) {
    return {
      title: "Stock insuficiente",
      message: `Solo hay ${stockRow.quantity} unidades disponibles de ${itemName} (talla ${form.size_label}). No se puede entregar ${form.quantity}.`,
    };
  }
  if (!stockRow) {
    return {
      title: "Sin stock registrado",
      message: `No hay stock registrado para ${itemName} (talla ${form.size_label}). No se puede entregar un item sin inventario.`,
    };
  }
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
    return {
      title: "Entrega duplicada detectada",
      message: `Este trabajador ya recibio ${itemName} (talla ${form.size_label}) hoy: ${dupInfo}. Verifica si es necesario o usa una justificacion valida.`,
    };
  }
  return null;
}
