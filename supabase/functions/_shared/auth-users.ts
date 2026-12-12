import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

export interface AuthUserByEmail {
  id: string;
  email: string;
  created_at?: string | null;
}

export async function findAuthUserByEmail(
  svc: SupabaseClient,
  email: string,
): Promise<AuthUserByEmail | undefined> {
  const normalized = email.trim().toLowerCase();
  if (!normalized) return undefined;
  const { data, error } = await svc.rpc("find_auth_user_by_email", {
    p_email: normalized,
  });
  if (error) throw error;
  const row = Array.isArray(data) ? data[0] : data;
  if (!row || typeof row.id !== "string" || typeof row.email !== "string") return undefined;
  return {
    id: row.id,
    email: row.email,
    created_at: typeof row.created_at === "string" ? row.created_at : null,
  };
}

export async function createAuthUserIfMissing(
  svc: SupabaseClient,
  email: string,
  suppliedPassword: string | undefined,
  generatePassword: () => string,
  isPasswordAllowed: (value: string) => boolean,
): Promise<{ id: string; temporaryPassword?: string; reused: boolean }> {
  const existing = await findAuthUserByEmail(svc, email);
  if (existing) return { id: existing.id, reused: true };

  const nextPassword = suppliedPassword || generatePassword();
  if (!isPasswordAllowed(nextPassword)) throw new Error("PASSWORD_POLICY");
  const { data, error } = await svc.auth.admin.createUser({
    email: email.trim().toLowerCase(),
    password: nextPassword,
    email_confirm: true,
  });
  if (error || !data.user) throw error || new Error("AUTH_CREATE_FAILED");
  return {
    id: data.user.id,
    temporaryPassword: suppliedPassword ? undefined : nextPassword,
    reused: false,
  };
}
