import type { Worker } from "./types";

export function createWorkerNameLookup(workers: readonly Pick<Worker, "rut" | "full_name">[]) {
  const namesByRut = new Map<string, string>();
  for (const { rut, full_name } of workers) {
    if (!namesByRut.has(rut)) namesByRut.set(rut, full_name);
  }

  return (rut: string | null | undefined): string =>
    rut == null ? "—" : (namesByRut.get(rut) ?? rut);
}
