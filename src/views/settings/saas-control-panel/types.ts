export interface TenantOverview {
  tenant_id: string;
  tenant_name: string;
  tenant_slug: string;
  tenant_active: boolean;
  tenant_status: "pendiente" | "activa" | "suspendida" | "cortada" | string | null;
  tenant_type: "company" | "branch" | null;
  parent_tenant_id: string | null;
  branch_manager_name: string | null;
  branch_manager_worker_id: string | null;
  plan_code: string | null;
  plan_name: string | null;
  subscription_status: string | null;
  isolation_mode: string | null;
  deployment_status: string | null;
  max_users: number | null;
  member_count: number;
}
export interface TenantStorageUsage {
  tenant_id: string;
  usage_date: string;
  records_count: number | null;
  files_count: number | null;
  storage_bytes: number | null;
  plan_storage_limit_bytes: number | null;
  usage_breakdown?: Record<string, { records: number; bytes: number }> | null;
}
export interface Plan {
  id: string;
  code: string;
  name: string;
  description: string | null;
  max_users: number | null;
  storage_limit_bytes?: number | null;
  feature_keys: Record<string, boolean>;
}
export interface CarteraForm {
  id?: string;
  tenant_id: string;
  payment_status: string;
  next_payment_date: string;
  monthly_amount: string;
  iva_amount: string;
  notes: string;
  company_rut: string;
  legal_representative_name: string;
  legal_representative_rut: string;
  billing_email: string;
  billing_phone: string;
  billing_address: string;
  payment_day: string;
}

export interface SaasCarteraAccount {
  id: string;
  tenant_id: string;
  payment_status: string;
  next_payment_date: string | null;
  monthly_amount: number | null;
  iva_amount: number | null;
  notes: string | null;
  company_rut: string | null;
  legal_representative_name: string | null;
  legal_representative_rut: string | null;
  billing_email: string | null;
  billing_phone: string | null;
  billing_address: string | null;
  payment_day: number | null;
}

export interface SaasBillingNotice {
  id: string;
  tenant_id: string;
  account_id: string | null;
  folio: string;
  period_start: string;
  period_end: string;
  issue_date: string;
  due_date: string;
  status: "draft" | "pending" | "paid" | "overdue" | "cancelled" | string;
  description: string;
  net_amount: number;
  tax_rate: number;
  tax_amount: number;
  total_amount: number;
  recipient_name: string | null;
  recipient_rut: string | null;
  recipient_email: string | null;
  notes: string | null;
  pdf_generated_at: string | null;
  metadata: Record<string, unknown> | null;
  created_at: string;
}

export interface SaasInternalNotification {
  id: string;
  tenant_id: string;
  template_key: string;
  title: string;
  message: string;
  priority: string;
  created_at: string;
  read_at: string | null;
}

export interface SaasTenantContract {
  id: string;
  tenant_id: string;
  title: string;
  contract_url: string;
  status: "draft" | "active" | "expired" | "cancelled" | string;
  counterparty_name: string | null;
  counterparty_rut: string | null;
  signed_at: string | null;
  expires_at: string | null;
  notes: string | null;
}

export interface SaasOnboardingProfile {
  tenant_id: string;
  contact_name: string | null;
  primary_email: string | null;
  alternate_email: string | null;
  access_path: string | null;
  help_path: string | null;
  manual_url: string | null;
  support_email: string | null;
  support_phone: string | null;
  support_whatsapp: string | null;
  support_hours: string | null;
  support_url: string | null;
  provider_legal_name: string | null;
  provider_rut: string | null;
  bank_name: string | null;
  account_type: string | null;
  account_number: string | null;
  account_holder: string | null;
  account_holder_rut: string | null;
  billing_email: string | null;
  billing_legal_notice: string | null;
}

export interface SaasOnboardingDelivery {
  id: string;
  tenant_id: string;
  recipient_name: string | null;
  recipient_email: string;
  subject: string;
  status: "draft" | "queued" | "sent" | "failed" | string;
  provider: string | null;
  error_message: string | null;
  sent_at: string | null;
  created_at: string;
}

export interface OperationalEvent {
  action: string;
  entity: string | null;
  entity_label: string | null;
  details: Record<string, unknown> | null;
  created_at: string;
  tenant_id: string | null;
}

export interface TenantBranding {
  tenant_id: string;
  tenant_name: string;
  company_name: string;
  logo_url: string;
  color_theme: string;
  glass_opacity: string;
  visual_assets: {
    favicon_url?: string;
    header_image_url?: string;
    hero_image_url?: string;
    hero_opacity?: number;
    navigation?: {
      layout?: "sidebar" | "bottom";
      opacity?: number;
    };
    icon_urls?: {
      brand?: string;
      hero?: string;
      feature?: string;
      cta?: string;
    };
    landing?: {
      hero_title?: string;
      hero_description?: string;
      cta_label?: string;
    };
  };
  landing_enabled?: boolean;
  landing_cta_label?: string;
}
