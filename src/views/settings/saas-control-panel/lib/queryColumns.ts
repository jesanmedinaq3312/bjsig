export const CARTERA_COLUMNS =
  "id, tenant_id, payment_status, next_payment_date, monthly_amount, iva_amount, notes, company_rut, legal_representative_name, legal_representative_rut, billing_email, billing_phone, billing_address, payment_day";
export const BILLING_NOTICE_COLUMNS =
  "id, tenant_id, account_id, folio, period_start, period_end, issue_date, due_date, status, description, net_amount, tax_rate, tax_amount, total_amount, recipient_name, recipient_rut, recipient_email, notes, pdf_generated_at, metadata, created_at";
export const CONTRACT_COLUMNS =
  "id, tenant_id, title, contract_url, status, counterparty_name, counterparty_rut, signed_at, expires_at, notes";
export const NOTIFICATION_COLUMNS =
  "id, tenant_id, template_key, title, message, priority, created_at, read_at";
export const ONBOARDING_PROFILE_COLUMNS =
  "tenant_id, contact_name, primary_email, alternate_email, access_path, help_path, manual_url, support_email, support_phone, support_whatsapp, support_hours, support_url, provider_legal_name, provider_rut, bank_name, account_type, account_number, account_holder, account_holder_rut, billing_email, billing_legal_notice";
export const ONBOARDING_DELIVERY_COLUMNS =
  "id, tenant_id, recipient_name, recipient_email, subject, status, provider, error_message, sent_at, created_at";
