import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { createAuthUserIfMissing, findAuthUserByEmail } from "./auth-users.ts";

function equal(actual: unknown, expected: unknown, message: string): void {
  if (actual !== expected)
    throw new Error(`${message}: expected ${String(expected)}, received ${String(actual)}`);
}

Deno.test("findAuthUserByEmail uses the targeted SQL RPC and normalizes the email", async () => {
  const calls: Array<{ name: string; args: Record<string, unknown> }> = [];
  const svc = {
    rpc(name: string, args: Record<string, unknown>) {
      calls.push({ name, args });
      return Promise.resolve({
        data: [
          { id: "auth-1", email: "ana_perez@example.test", created_at: "2026-01-01T00:00:00Z" },
        ],
        error: null,
      });
    },
    auth: {
      admin: {
        listUsers: () => {
          throw new Error("listUsers must not be called");
        },
      },
    },
  };
  const user = await findAuthUserByEmail(
    svc as unknown as SupabaseClient,
    " Ana_Perez@example.test ",
  );
  equal(calls[0].name, "find_auth_user_by_email", "lookup RPC");
  equal(calls[0].args.p_email, "ana_perez@example.test", "normalized RPC input");
  equal(user?.id, "auth-1", "resolved Auth identity");
});

Deno.test("createAuthUserIfMissing never changes an existing identity password", async () => {
  const calls: string[] = [];
  const svc = {
    rpc: () =>
      Promise.resolve({
        data: [{ id: "auth-existing", email: "worker@example.test" }],
        error: null,
      }),
    auth: {
      admin: {
        createUser: () => {
          calls.push("create");
          throw new Error("existing identity must not be created");
        },
        updateUserById: () => {
          calls.push("update");
          throw new Error("existing password must not be reset");
        },
      },
    },
  };
  const result = await createAuthUserIfMissing(
    svc as unknown as SupabaseClient,
    "worker@example.test",
    "IgnoredSuppliedPassword!1",
    () => "GeneratedPassword!1",
    () => true,
  );
  equal(result.id, "auth-existing", "existing identity id");
  equal(result.reused, true, "existing identity marker");
  equal(result.temporaryPassword, undefined, "no password is reported");
  equal(calls.length, 0, "no Auth create or update call");
});
