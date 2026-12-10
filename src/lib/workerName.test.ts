import { describe, expect, it } from "vitest";
import { createWorkerNameLookup } from "./workerName";

const workers = [
  { rut: "12.345.678-9", full_name: "Ana Pérez" },
  { rut: "9.876.543-2", full_name: "Luis Soto" },
];

describe("createWorkerNameLookup", () => {
  it("returns the matching worker's full name", () => {
    expect(createWorkerNameLookup(workers)("12.345.678-9")).toBe("Ana Pérez");
  });

  it("returns the RUT when no worker matches", () => {
    expect(createWorkerNameLookup(workers)("1-9")).toBe("1-9");
  });

  it("returns the RUT when the worker list is empty", () => {
    expect(createWorkerNameLookup([])("1-9")).toBe("1-9");
  });

  it("uses the same dash fallback for a missing RUT", () => {
    const lookup = createWorkerNameLookup(workers);
    expect(lookup(null)).toBe("—");
    expect(lookup(undefined)).toBe("—");
  });

  it("preserves the first match when RUTs are duplicated", () => {
    const lookup = createWorkerNameLookup([
      { rut: "1-9", full_name: "First" },
      { rut: "1-9", full_name: "Second" },
    ]);
    expect(lookup("1-9")).toBe("First");
  });
});
