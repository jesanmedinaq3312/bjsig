import type { Dispatch, SetStateAction } from "react";
import type { OnboardingForm } from "@/components/saas/OnboardingWelcomeModal";
import { callEdgeFunction } from "@/lib/edgeFunctions";
import { isHttpUrl, isOptionalHttpUrl } from "@/lib/validation/httpUrl";
import { supabase } from "@/lib/supabase";
import type { SaasOnboardingDelivery, SaasOnboardingProfile, TenantOverview } from "../types";
import { ONBOARDING_DELIVERY_COLUMNS, ONBOARDING_PROFILE_COLUMNS } from "../lib/queryColumns";

type UseSaasOnboardingOptions = {
  onboardingProfiles: SaasOnboardingProfile[];
  setOnboardingProfiles: Dispatch<SetStateAction<SaasOnboardingProfile[]>>;
  setOnboardingDeliveries: Dispatch<SetStateAction<SaasOnboardingDelivery[]>>;
  setOnboardingForm: Dispatch<SetStateAction<OnboardingForm | null>>;
  setBusy: Dispatch<SetStateAction<boolean>>;
  setMessage: Dispatch<SetStateAction<string | null>>;
  load: () => Promise<void>;
};

export function useSaasOnboarding({
  onboardingProfiles,
  setOnboardingProfiles,
  setOnboardingDeliveries,
  setOnboardingForm,
  setBusy,
  setMessage,
  load,
}: UseSaasOnboardingOptions) {
  function openOnboarding(
    tenant: Pick<TenantOverview, "tenant_id" | "tenant_name">,
    email = "",
    temporaryPassword?: string,
  ) {
    const profile = onboardingProfiles.find((item) => item.tenant_id === tenant.tenant_id);
    const origin = window.location.origin;
    setOnboardingForm({
      tenant_id: tenant.tenant_id,
      company_name: tenant.tenant_name,
      contact_name: profile?.contact_name ?? "",
      primary_email: email || profile?.primary_email || "",
      alternate_email: profile?.alternate_email ?? "",
      access_path: profile?.access_path || `${origin}/admin`,
      help_path: profile?.help_path || `${origin}/terminos`,
      manual_url: profile?.manual_url ?? "",
      support_email: profile?.support_email ?? "",
      support_phone: profile?.support_phone ?? "",
      support_whatsapp: profile?.support_whatsapp ?? "",
      support_hours: profile?.support_hours ?? "",
      support_url: profile?.support_url ?? "",
      provider_legal_name: profile?.provider_legal_name ?? "",
      provider_rut: profile?.provider_rut ?? "",
      bank_name: profile?.bank_name ?? "",
      account_type: profile?.account_type ?? "",
      account_number: profile?.account_number ?? "",
      account_holder: profile?.account_holder ?? "",
      account_holder_rut: profile?.account_holder_rut ?? "",
      billing_email: profile?.billing_email ?? "",
      billing_legal_notice:
        profile?.billing_legal_notice ||
        "Los avisos de cobro no reemplazan una factura electrónica ni un DTE.",
      subject: `Bienvenido a ${tenant.tenant_name} — acceso inicial`,
      temporary_password: temporaryPassword,
    });
  }

  async function saveOnboardingProfile(form: OnboardingForm): Promise<{ error?: string }> {
    if (
      !isHttpUrl(form.access_path) ||
      !isOptionalHttpUrl(form.help_path) ||
      !isOptionalHttpUrl(form.manual_url)
    ) {
      return { error: "Las rutas de acceso, ayuda y manual deben ser URLs http(s) válidas." };
    }
    setBusy(true);
    const { data: userData } = await supabase.auth.getUser();
    const { data, error } = await supabase
      .from("saas_onboarding_profiles")
      .upsert(
        {
          tenant_id: form.tenant_id,
          contact_name: form.contact_name.trim() || null,
          primary_email: form.primary_email.trim().toLowerCase(),
          alternate_email: form.alternate_email.trim().toLowerCase() || null,
          access_path: form.access_path.trim(),
          help_path: form.help_path.trim() || null,
          manual_url: form.manual_url.trim() || null,
          support_email: form.support_email.trim().toLowerCase() || null,
          support_phone: form.support_phone.trim() || null,
          support_whatsapp: form.support_whatsapp.trim() || null,
          support_hours: form.support_hours.trim() || null,
          support_url: form.support_url.trim() || null,
          provider_legal_name: form.provider_legal_name.trim() || null,
          provider_rut: form.provider_rut.trim() || null,
          bank_name: form.bank_name.trim() || null,
          account_type: form.account_type.trim() || null,
          account_number: form.account_number.trim() || null,
          account_holder: form.account_holder.trim() || null,
          account_holder_rut: form.account_holder_rut.trim() || null,
          billing_email: form.billing_email.trim().toLowerCase() || null,
          billing_legal_notice: form.billing_legal_notice.trim() || null,
          updated_by_email: userData.user?.email ?? null,
        },
        { onConflict: "tenant_id" },
      )
      .select(ONBOARDING_PROFILE_COLUMNS)
      .single();
    if (error) {
      setBusy(false);
      return { error: error.message };
    }
    setOnboardingProfiles((rows) => [
      ...rows.filter((row) => row.tenant_id !== form.tenant_id),
      data as SaasOnboardingProfile,
    ]);
    setBusy(false);
    return {};
  }

  async function saveOnboardingDraft(form: OnboardingForm): Promise<{ error?: string }> {
    const profileResult = await saveOnboardingProfile(form);
    if (profileResult.error) return profileResult;
    const { data: userData } = await supabase.auth.getUser();
    const { data, error } = await supabase
      .from("saas_onboarding_deliveries")
      .insert({
        tenant_id: form.tenant_id,
        recipient_name: form.contact_name.trim() || null,
        recipient_email: form.primary_email.trim().toLowerCase(),
        subject: form.subject.trim(),
        status: "draft",
        provider: "draft",
        created_by_email: userData.user?.email ?? null,
      })
      .select(ONBOARDING_DELIVERY_COLUMNS)
      .single();
    if (error) return { error: error.message };
    setOnboardingDeliveries((rows) => [data as SaasOnboardingDelivery, ...rows]);
    setMessage("Onboarding guardado como borrador. La credencial temporal no se persistió.");
    return {};
  }

  async function sendOnboarding(form: OnboardingForm): Promise<{ error?: string }> {
    const profileResult = await saveOnboardingProfile(form);
    if (profileResult.error) return profileResult;
    const {
      temporary_password: _temporaryPassword,
      access_path,
      help_path,
      manual_url,
      ...otherEmailFields
    } = form;
    void _temporaryPassword;
    const emailPayload = {
      ...otherEmailFields,
      access_path: access_path.trim(),
      help_path: help_path.trim() || undefined,
      manual_url: manual_url.trim() || undefined,
    };
    const { data, error } = await callEdgeFunction<{ ok: boolean; delivery_id?: string }>(
      "send-tenant-onboarding",
      emailPayload,
    );
    if (error) {
      await saveOnboardingDraft(form);
      return { error: `${error}. Se guardó un borrador sin credenciales.` };
    }
    setMessage(data?.ok ? "Bienvenida enviada y registrada." : "Bienvenida procesada.");
    await load();
    return {};
  }

  return { openOnboarding, saveOnboardingDraft, sendOnboarding };
}
