import { describe, expect, it } from "vitest";
import {
  filterDashboardStorage,
  getPriorityDashboardRows,
  type DashboardMonitoringRow,
  type DashboardStorageRow,
} from "./adminDashboard.functions";

const acme = {
  tenant_id: "1",
  tenant_name: "Acme Seguridad",
  tenant_slug: "acme-seguridad",
  tenant_status: "activa",
};
const bravo = {
  tenant_id: "2",
  tenant_name: "Bravo Industrial",
  tenant_slug: "bravo-industrial",
  tenant_status: "activa",
};
const archived = {
  tenant_id: "3",
  tenant_name: "Empresa Archivada",
  tenant_slug: "empresa-archivada",
  tenant_status: "cortada",
};

const monitoringRows: DashboardMonitoringRow[] = [
  { tenant: acme, status: "healthy", errorCount: 0, recentCount: 3 },
  { tenant: bravo, status: "attention", errorCount: 2, recentCount: 5 },
  { tenant: archived, status: "attention", errorCount: 8, recentCount: 1 },
];

const storageRows: DashboardStorageRow[] = monitoringRows.map((row, index) => ({
  tenant: row.tenant,
  latest: null,
  usedBytes: (index + 1) * 100,
  limitBytes: 1_000,
  percentage: (index + 1) * 10,
}));

describe("admin dashboard filters", () => {
  it("filters by company name or slug without changing the original rows", () => {
    const result = filterDashboardStorage(storageRows, monitoringRows, "BRAVO", "all");

    expect(result.map(({ tenant }) => tenant.tenant_id)).toEqual(["2"]);
    expect(storageRows).toHaveLength(3);
  });

  it("filters by health state and excludes archived companies", () => {
    expect(
      filterDashboardStorage(storageRows, monitoringRows, "", "healthy").map(
        ({ tenant }) => tenant.tenant_id,
      ),
    ).toEqual(["1"]);
    expect(
      filterDashboardStorage(storageRows, monitoringRows, "", "attention").map(
        ({ tenant }) => tenant.tenant_id,
      ),
    ).toEqual(["2"]);
  });

  it("prioritizes attention rows, applies search, and respects the limit", () => {
    const result = getPriorityDashboardRows(monitoringRows, "industrial", 1);

    expect(result).toHaveLength(1);
    expect(result[0]).toMatchObject({
      tenant: { tenant_id: "2" },
      errorCount: 2,
      status: "attention",
    });
  });

  it("returns an empty priority state when no company matches", () => {
    expect(getPriorityDashboardRows(monitoringRows, "inexistente")).toEqual([]);
  });
});
