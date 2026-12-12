import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { checkAndRecordEdgeRateLimit } from "./rate-limit.ts";

function equal(actual: unknown, expected: unknown, message: string): void {
  if (actual !== expected)
    throw new Error(`${message}: expected ${String(expected)}, received ${String(actual)}`);
}

Deno.test("edge rate limit sends only a SHA-256 bucket and forwards the cap", async () => {
  let args: Record<string, unknown> | undefined;
  const svc = {
    rpc: (_name: string, value: Record<string, unknown>) => {
      args = value;
      return Promise.resolve({ data: true, error: null });
    },
  };
  equal(
    await checkAndRecordEdgeRateLimit(svc as unknown as SupabaseClient, "ip:203.0.113.1", 100, 900),
    "allowed",
    "decision",
  );
  equal(typeof args?.p_bucket_key, "string", "hashed key exists");
  equal((args?.p_bucket_key as string).length, 64, "hash length");
  equal(args?.p_max_attempts, 100, "attempt cap");
  equal(args?.p_window_seconds, 900, "window");
});

Deno.test("edge rate limit fails closed when the service RPC errors", async () => {
  const svc = { rpc: () => Promise.resolve({ data: null, error: new Error("offline") }) };
  equal(
    await checkAndRecordEdgeRateLimit(svc as unknown as SupabaseClient, "bucket", 10, 60),
    "unavailable",
    "fail-closed status",
  );
});
