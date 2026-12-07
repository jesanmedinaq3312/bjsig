import { describe, expect, it } from "vitest";
import { getEppPermissions } from "@/views/epp-warehouse/permissions";
import { assertDeliveryInput, findDeliveryBlock } from "@/views/epp-warehouse/deliveryRules";
import type { DeliverForm } from "@/views/epp-warehouse/types";

const form = {
  worker_rut: "11.111.111-1",
  item_id: "i1",
  size_label: "M",
  quantity: 2,
  justification: "x",
  condition: "Nuevo",
  notes: "",
} as DeliverForm;
const noQr = { confirmed_via_qr: false, confirmed_scan_rut: null };

describe("EPP permissions", () => {
  it("superadmin can do everything and is not bodeguero", () => {
    const p = getEppPermissions("superadmin");
    expect(p.canDeleteEpp && p.canManageItems).toBe(true);
    expect(p.isBodeguero).toBe(false);
  });
  it("delivery-only user is bodeguero", () => {
    expect(getEppPermissions("admin", { can_epp_deliver: true }).isBodeguero).toBe(true);
  });
});

describe("EPP delivery rules", () => {
  it("rejects non-positive quantity", () => {
    expect(() => assertDeliveryInput({ ...form, quantity: 0 }, noQr)).toThrow();
  });
  it("rejects QR from another worker", () => {
    expect(() =>
      assertDeliveryInput(form, { confirmed_via_qr: true, confirmed_scan_rut: "22.222.222-2" }),
    ).toThrow();
  });
  it("blocks insufficient and missing stock", () => {
    expect(
      findDeliveryBlock(
        form,
        [{ item_id: "i1", size_label: "M", quantity: 1 }],
        [],
        "Casco",
        "2026-01-01",
      )?.title,
    ).toBe("Stock insuficiente");
    expect(findDeliveryBlock(form, [], [], "Casco", "2026-01-01")?.title).toBe(
      "Sin stock registrado",
    );
  });
  it("blocks same-day duplicate", () => {
    const d = {
      worker_rut: "111111111",
      item_id: "i1",
      size_label: "M",
      delivery_date: "2026-01-01",
      quantity: 1,
      confirmed_via_qr: false,
    };
    const block = findDeliveryBlock(
      { ...form, worker_rut: "111111111" },
      [{ item_id: "i1", size_label: "M", quantity: 5 }],
      [d],
      "Casco",
      "2026-01-01",
    );
    expect(block?.title).toBe("Entrega duplicada detectada");
  });
});
