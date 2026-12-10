import { describe, expect, it } from "vitest";
import { fmtCLP } from "./payroll";

describe("fmtCLP", () => {
  it("formats zero pesos without decimals", () => {
    expect(fmtCLP(0)).toBe("$0");
  });

  it("rounds fractional pesos and groups thousands", () => {
    expect(fmtCLP(1234.56)).toBe("$1.235");
  });
});
