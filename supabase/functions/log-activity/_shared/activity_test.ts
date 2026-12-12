import { parseNavigationEvent } from "./activity.ts";

function equal(actual: unknown, expected: unknown, message: string): void {
  if (actual !== expected)
    throw new Error(`${message}: expected ${String(expected)}, received ${String(actual)}`);
}

Deno.test("accepts only minimal navigation events and allowlisted reasons", () => {
  const event = parseNavigationEvent({
    action: "page_time",
    entity: "navigation",
    page_path: "/admin/workers?token=discarded",
    session_duration: 4.8,
    details: { reason: "route_change", secret: "must be ignored" },
    entity_label: "client-controlled label",
  });
  equal(event?.pagePath, "/admin/workers", "query string removed");
  equal(event?.durationSeconds, 4, "duration floored");
  equal(event?.reason, "route_change", "allowed reason retained");
});

Deno.test("rejects generic/falsified events, unknown routes and invalid durations", () => {
  equal(
    parseNavigationEvent({ action: "worker.delete", entity: "worker" }),
    null,
    "generic action",
  );
  equal(
    parseNavigationEvent({ action: "page_view", entity: "worker", page_path: "/admin/users" }),
    null,
    "wrong entity",
  );
  equal(
    parseNavigationEvent({ action: "page_view", entity: "navigation", page_path: "/evil" }),
    null,
    "unknown route",
  );
  equal(
    parseNavigationEvent({
      action: "page_time",
      entity: "navigation",
      page_path: "/worker/portal",
      session_duration: 0,
    }),
    null,
    "zero duration",
  );
  equal(
    parseNavigationEvent({
      action: "page_time",
      entity: "navigation",
      page_path: "/worker/portal",
      session_duration: 86401,
    }),
    null,
    "oversized duration",
  );
});
