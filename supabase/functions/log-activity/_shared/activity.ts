const ALLOWED_REASONS = new Set([
  "tab_hidden",
  "route_change",
  "unload",
  "component_unmount",
  "identity_changed",
]);

export interface NavigationEvent {
  action: "page_view" | "page_time";
  pagePath: string;
  durationSeconds: number | null;
  reason: string | null;
}

function safePagePath(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const path = value.trim().split(/[?#]/, 1)[0];
  if (
    !path ||
    path.length > 240 ||
    !(
      path === "/worker/portal" ||
      path === "/platform/saas" ||
      path === "/unknown" ||
      /^\/admin\/[a-z0-9_-]{1,80}$/i.test(path)
    )
  )
    return null;
  return path;
}

export function parseNavigationEvent(value: unknown): NavigationEvent | null {
  if (!value || typeof value !== "object" || Array.isArray(value)) return null;
  const payload = value as Record<string, unknown>;
  if (
    payload.entity !== "navigation" ||
    (payload.action !== "page_view" && payload.action !== "page_time")
  ) {
    return null;
  }
  const pagePath = safePagePath(payload.page_path);
  if (!pagePath) return null;

  let durationSeconds: number | null = null;
  if (payload.action === "page_time") {
    if (typeof payload.session_duration !== "number" || !Number.isFinite(payload.session_duration))
      return null;
    durationSeconds = Math.floor(payload.session_duration);
    if (durationSeconds < 1 || durationSeconds > 86400) return null;
  }

  const details =
    payload.details && typeof payload.details === "object" && !Array.isArray(payload.details)
      ? (payload.details as Record<string, unknown>)
      : {};
  const reason =
    typeof details.reason === "string" && ALLOWED_REASONS.has(details.reason)
      ? details.reason
      : null;
  return {
    action: payload.action,
    pagePath,
    durationSeconds,
    reason,
  };
}
