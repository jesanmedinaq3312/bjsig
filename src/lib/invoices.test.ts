import { beforeEach, describe, expect, it, vi } from "vitest";

const createSignedUrl = vi.hoisted(() => vi.fn());

vi.mock("./supabase", () => ({
  supabase: {
    storage: {
      from: vi.fn(() => ({ createSignedUrl })),
    },
  },
}));

import { getInvoiceSignedUrl } from "./invoices";

describe("getInvoiceSignedUrl", () => {
  beforeEach(() => createSignedUrl.mockReset());

  it("uses a one-hour expiration for invoice links", async () => {
    createSignedUrl.mockResolvedValue({
      data: { signedUrl: "https://example.test/signed" },
      error: null,
    });

    await expect(getInvoiceSignedUrl("tenant/invoices/tx.pdf")).resolves.toBe(
      "https://example.test/signed",
    );
    expect(createSignedUrl).toHaveBeenCalledWith("tenant/invoices/tx.pdf", 60 * 60);
  });
});
