import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

export type EdgeRateLimitDecision = "allowed" | "limited" | "unavailable";

export async function checkAndRecordEdgeRateLimit(
  svc: SupabaseClient,
  bucket: string,
  maxAttempts: number,
  windowSeconds: number,
): Promise<EdgeRateLimitDecision> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(bucket));
  const bucketKey = Array.from(new Uint8Array(digest), (byte) =>
    byte.toString(16).padStart(2, "0"),
  ).join("");
  try {
    const { data, error } = await svc.rpc("check_edge_rate_limit", {
      p_bucket_key: bucketKey,
      p_max_attempts: maxAttempts,
      p_window_seconds: windowSeconds,
    });
    if (error) return "unavailable";
    return data === true ? "allowed" : "limited";
  } catch {
    return "unavailable";
  }
}
