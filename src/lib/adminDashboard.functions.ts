export type DashboardTenant = {
  tenant_id: string;
  tenant_name: string;
  tenant_slug: string;
  tenant_status: string | null;
};

export type DashboardHealth = "all" | "healthy" | "attention";

export type DashboardStorageSnapshot = {
  usage_date: string;
  records_count: number | null;
  files_count: number | null;
  usage_breakdown?: Record<string, { records: number; bytes: number }> | null;
};

export type DashboardStorageRow = {
  tenant: DashboardTenant;
  latest: DashboardStorageSnapshot | null;
  usedBytes: number;
  limitBytes: number | null;
  percentage: number | null;
};

export type DashboardMonitoringRow = {
  tenant: DashboardTenant;
  errorCount: number;
  status: "healthy" | "attention";
  recentCount: number;
};

function matchesTenantQuery(tenant: DashboardTenant, query: string): boolean {
  const normalizedQuery = query.trim().toLowerCase();
  return (
    !normalizedQuery ||
    tenant.tenant_name.toLowerCase().includes(normalizedQuery) ||
    tenant.tenant_slug.toLowerCase().includes(normalizedQuery)
  );
}

export function filterDashboardStorage(
  rows: DashboardStorageRow[],
  monitoringRows: DashboardMonitoringRow[],
  query: string,
  health: DashboardHealth,
): DashboardStorageRow[] {
  const healthByTenant = new Map(monitoringRows.map((row) => [row.tenant.tenant_id, row.status]));

  return rows.filter(({ tenant }) => {
    const matchesHealth = health === "all" || healthByTenant.get(tenant.tenant_id) === health;
    return tenant.tenant_status !== "cortada" && matchesTenantQuery(tenant, query) && matchesHealth;
  });
}

export function getPriorityDashboardRows(
  rows: DashboardMonitoringRow[],
  query: string,
  limit = 4,
): DashboardMonitoringRow[] {
  return rows
    .filter((row) => row.status === "attention" && matchesTenantQuery(row.tenant, query))
    .slice(0, Math.max(0, limit));
}
