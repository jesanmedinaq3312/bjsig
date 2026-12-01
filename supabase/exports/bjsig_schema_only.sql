-- BJSIG — bootstrap de esquema vacío (PostgreSQL 17 / Supabase)
-- Fuente: catálogo del proyecto BJSIG, consulta del 2026-12-01.
-- Alcance: definición de 97 tablas (94 public, 3 private), 1 enum, 597 defaults,
-- 379 constraints, 185 índices no respaldados por constraints, 94 funciones,
-- RLS, 18 triggers, 362 policies de aplicación, 10 policies personalizadas de Storage
-- y ACL observadas. NO contiene filas de tablas, INSERT de semilla, usuarios ni archivos.
--
-- Requisitos: ejecutar solo en un proyecto Supabase NUEVO/vacío con PostgreSQL 17,
-- roles Supabase (anon/authenticated/service_role/authenticator), auth.users y el esquema
-- storage ya provisionados. El archivo no crea ni reemplaza objetos internos de Auth/Storage.
-- Aplicar con permisos de postgres/owner. No es idempotente ni una migración incremental;
-- no contiene DROP/TRUNCATE y no se ha ejecutado contra una base vacía para probar restore.
-- Las policies ON storage.objects se recrean al final, pero dependen de Storage existente.
-- Se solicita pgcrypto en el esquema extensions porque los cuerpos usan extensions.digest().
-- Otras extensiones/configuración de la instancia deben revisarse por separado en destino.
-- Tras el bootstrap, configurar por separado Auth, usuarios, buckets/objetos, secretos y
-- variables de Edge Functions, otras extensiones, Realtime/publication y ajustes del proyecto.
--
BEGIN;
SET LOCAL search_path = pg_catalog, public, private, extensions, auth, storage;

CREATE SCHEMA IF NOT EXISTS private;
CREATE SCHEMA IF NOT EXISTS extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


-- 1. Tipos de aplicación
CREATE TYPE private.gps_capture_event_type AS ENUM ('captured', 'rejected');


-- 2. Tablas vacías: columnas, tipos, nulabilidad e identidades/generadas; defaults se aplican después de crear funciones.
CREATE TABLE private.gps_capture_events (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    session_id uuid NOT NULL,
    event_type private.gps_capture_event_type NOT NULL,
    captured_at timestamp with time zone,
    recorded_at timestamp with time zone NOT NULL,
    user_email text,
    ip_address text,
    user_agent text,
    details jsonb NOT NULL);

CREATE TABLE private.gps_gate_settings (
    id smallint NOT NULL,
    enabled boolean NOT NULL);

CREATE TABLE private.gps_session_attestations (
    user_id uuid NOT NULL,
    session_id uuid NOT NULL,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    accuracy_m double precision NOT NULL,
    captured_at timestamp with time zone NOT NULL,
    recorded_at timestamp with time zone NOT NULL,
    user_email text,
    ip_address text,
    user_agent text);

CREATE TABLE public.activity_logs (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    user_email text,
    action text,
    entity text,
    entity_id uuid,
    entity_label text,
    details jsonb,
    ip_hint text,
    user_agent text,
    user_role text,
    session_id uuid,
    session_duration integer,
    page_path text,
    device_id text,
    latitude double precision,
    longitude double precision,
    fingerprint text,
    cookie_data jsonb,
    referrer text,
    viewport text);

CREATE TABLE public.allowed_emails (
    id uuid NOT NULL,
    email text NOT NULL,
    role text NOT NULL,
    active boolean NOT NULL,
    permissions jsonb NOT NULL,
    worker_rut text,
    tenant_id uuid,
    created_at timestamp with time zone NOT NULL,
    must_change_password boolean NOT NULL,
    ad_synced boolean NOT NULL,
    password_set_at timestamp with time zone,
    access_expires_at timestamp with time zone);

CREATE TABLE public.ast_logs (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.attendance_rectifications (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    scan_event_id uuid,
    worker_rut text NOT NULL,
    proposed_scan_type text,
    proposed_at timestamp with time zone NOT NULL,
    reason text NOT NULL,
    requested_by text NOT NULL,
    status text NOT NULL,
    worker_response_at timestamp with time zone,
    worker_comment text,
    worker_ip text,
    prev_hash text,
    row_hash text,
    response_hash text,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.attendance_reports (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text NOT NULL,
    period_type text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    summary jsonb NOT NULL,
    row_hash text NOT NULL,
    worker_status text NOT NULL,
    worker_response_at timestamp with time zone,
    worker_comment text,
    response_hash text,
    generated_by text,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.attendance_time_sync (
    id uuid NOT NULL,
    checked_at timestamp with time zone NOT NULL,
    official_time timestamp with time zone,
    offset_ms integer,
    source text NOT NULL,
    within_tolerance boolean NOT NULL,
    error text);

CREATE TABLE public.brain_graph_layout (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    node_id text NOT NULL,
    x double precision NOT NULL,
    y double precision NOT NULL,
    z double precision NOT NULL,
    pinned boolean NOT NULL);

CREATE TABLE public.brain_graph_links (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    source text NOT NULL,
    target text NOT NULL,
    kind text NOT NULL);

CREATE TABLE public.brain_graph_nodes (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    category text NOT NULL,
    lines integer NOT NULL,
    path text NOT NULL);

CREATE TABLE public.circular_acknowledgments (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    circular_id uuid,
    acknowledged_at timestamp with time zone);

CREATE TABLE public.circulars (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    title text,
    body text,
    target_audience text,
    department_id uuid,
    published_by text,
    published_at timestamp with time zone,
    ack_required boolean,
    category text);

CREATE TABLE public.cloud_documents (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.correction_requests (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.cphs_meetings (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.customers (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.daily_shifts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    date date NOT NULL,
    worker_rut text NOT NULL,
    attendance_status text NOT NULL,
    shift_name text NOT NULL,
    ast_signed boolean NOT NULL,
    calculated_hht numeric NOT NULL,
    notes text,
    created_at timestamp with time zone NOT NULL,
    epp_inicio jsonb NOT NULL,
    epp_termino jsonb NOT NULL);

CREATE TABLE public.data_consent (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.data_rights_requests (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.departments (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name text NOT NULL,
    parent_department_id uuid,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.epp_deliveries (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    item_id uuid,
    quantity integer,
    delivery_date date);

CREATE TABLE public.epp_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name text NOT NULL,
    label text,
    status text,
    data jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.epp_logs (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    condition text,
    delivery_date date,
    digital_signature text);

CREATE TABLE public.epp_returns (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    delivery_id uuid,
    item_id uuid,
    worker_rut text,
    quantity integer NOT NULL,
    return_date date NOT NULL,
    condition text,
    notes text,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.epp_stock (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    item_id uuid,
    size_label text,
    quantity integer NOT NULL,
    data jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL,
    min_quantity integer);

CREATE TABLE public.external_services (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    service_name text NOT NULL,
    provider text,
    monthly_cost numeric NOT NULL,
    status text NOT NULL,
    data jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.finiquito_records (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    termination_date date,
    termination_reason text,
    worker_name text,
    hire_date date,
    end_date date,
    reason text,
    base_salary numeric,
    years_of_service integer,
    months_of_service integer,
    vacation_days_pending numeric,
    indemnizacion_anios_servicio numeric,
    indemnizacion_sustitutiva numeric,
    vacaciones_no_gozadas numeric,
    gratificacion numeric,
    total_finiquito numeric,
    notes text,
    created_by_email text);

CREATE TABLE public.harassment_reports (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.hhc_plan (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    planned_hours numeric NOT NULL,
    executed_hours numeric NOT NULL);

CREATE TABLE public.honeytokens (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.incidents_ds44 (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    event_date date NOT NULL,
    type text NOT NULL,
    severity text NOT NULL,
    description text NOT NULL,
    worker_rut text,
    days_lost integer NOT NULL,
    days_charge integer NOT NULL,
    created_at timestamp with time zone NOT NULL,
    category text);

CREATE TABLE public.internal_loans (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.invoice_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    invoice_id uuid,
    line_number integer,
    description text,
    quantity numeric,
    unit_price numeric,
    line_total numeric,
    exemption_flag boolean,
    line_subtotal numeric);

CREATE TABLE public.invoices (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    document_type text,
    folio integer,
    customer_id uuid,
    quote_id uuid,
    issue_date date,
    due_date date,
    subtotal numeric,
    exempt_amount numeric,
    tax_rate numeric,
    tax_amount numeric,
    total numeric,
    payment_method text,
    sii_track_code text,
    sii_status text,
    notes text,
    created_by text);

CREATE TABLE public.iper_entries (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.iso_audits (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.login_attempts (
    id uuid NOT NULL,
    identifier text NOT NULL,
    ip_hint text,
    success boolean NOT NULL,
    tenant_id uuid,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.medical_licenses (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.payroll_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    period_id uuid,
    days_present integer,
    days_absent integer,
    regular_hours numeric,
    overtime_hours numeric,
    base_salary_amount numeric,
    gross_income numeric,
    afp_deduction numeric,
    health_deduction numeric,
    other_deductions numeric,
    net_pay numeric,
    days_license integer,
    days_permission integer,
    meal_allowance_amount numeric,
    mobility_allowance_amount numeric,
    bonus_amount numeric,
    taxable_income numeric,
    tax_deduction numeric,
    bonuses_detail jsonb,
    deductions_detail jsonb,
    generated_at timestamp with time zone);

CREATE TABLE public.payroll_periods (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    period_label text,
    period_month integer,
    period_year integer,
    start_date date,
    end_date date,
    notes text);

CREATE TABLE public.performance_evaluations (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.performance_feedback (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.performance_objectives (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.public_landing_settings (
    id smallint NOT NULL,
    visual_assets jsonb NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.purchase_order_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    purchase_order_id uuid,
    line_number integer,
    description text,
    quantity numeric,
    unit_price numeric,
    line_total numeric,
    received_qty numeric);

CREATE TABLE public.purchase_orders (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    po_number text,
    supplier_id uuid,
    issue_date date,
    expected_date date,
    subtotal numeric,
    tax_rate numeric,
    tax_amount numeric,
    total numeric,
    received_amount numeric,
    notes text,
    created_by text);

CREATE TABLE public.qr_scan_events (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    scan_type text,
    scan_date date,
    scan_time text,
    validated boolean NOT NULL,
    notes text,
    latitude numeric,
    longitude numeric,
    gps_accuracy numeric,
    device_id text,
    gps_missing boolean NOT NULL,
    idempotency_key text,
    server_received_at timestamp with time zone,
    official_offset_ms integer,
    time_source text,
    time_within_tolerance boolean,
    receipt_code text,
    prev_hash text,
    row_hash text,
    captured_scan_date date,
    captured_scan_time text,
    chain_sequence bigint);

CREATE TABLE public.quote_items (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    quote_id uuid,
    line_number integer,
    description text,
    quantity numeric,
    unit_price numeric,
    line_total numeric);

CREATE TABLE public.quotes (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    quote_number text,
    customer_id uuid,
    issue_date date,
    valid_until date,
    subtotal numeric,
    tax_rate numeric,
    tax_amount numeric,
    total numeric,
    notes text,
    created_by text);

CREATE TABLE public.saas_billing_notices (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    account_id uuid,
    folio text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    issue_date date NOT NULL,
    due_date date NOT NULL,
    status text NOT NULL,
    description text NOT NULL,
    net_amount numeric(14,2) NOT NULL,
    tax_rate numeric(6,4) NOT NULL,
    tax_amount numeric(14,2) NOT NULL,
    total_amount numeric(14,2) NOT NULL,
    recipient_name text,
    recipient_rut text,
    recipient_email text,
    notes text,
    pdf_generated_at timestamp with time zone,
    metadata jsonb NOT NULL,
    created_by_email text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_customer_accounts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    payment_status text NOT NULL,
    next_payment_date date,
    monthly_amount numeric NOT NULL,
    iva_amount numeric NOT NULL,
    notes text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    company_rut text,
    legal_representative_name text,
    legal_representative_rut text,
    billing_email text,
    billing_phone text,
    billing_address text,
    payment_day smallint);

CREATE TABLE public.saas_customer_notifications (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    template_key text NOT NULL,
    channel text NOT NULL,
    message text NOT NULL,
    created_at timestamp with time zone NOT NULL,
    title text NOT NULL,
    priority text NOT NULL,
    created_by_email text,
    read_at timestamp with time zone,
    read_by uuid,
    metadata jsonb NOT NULL);

CREATE TABLE public.saas_data_assets (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name text NOT NULL,
    description text,
    source_system text,
    data_category text NOT NULL,
    sensitivity_level text NOT NULL,
    owner_name text,
    location text,
    record_count bigint NOT NULL,
    storage_bytes bigint NOT NULL,
    sync_frequency text,
    last_synced_at timestamp with time zone,
    retention_days integer,
    status text NOT NULL,
    contains_personal_data boolean NOT NULL,
    contains_sensitive_data boolean NOT NULL,
    has_backup boolean NOT NULL,
    last_backup_at timestamp with time zone,
    legal_hold boolean NOT NULL,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_data_audit_events (
    id uuid NOT NULL,
    tenant_id uuid,
    actor_user_id uuid,
    action text NOT NULL,
    resource_type text NOT NULL,
    resource_id uuid,
    classification text,
    outcome text NOT NULL,
    metadata jsonb NOT NULL,
    ip_address inet,
    user_agent text,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_data_governance_profiles (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    maturity_level text NOT NULL,
    treatment_owner text,
    security_contact text,
    emergency_contact text,
    storage_region text,
    default_retention_days integer,
    has_personal_data boolean NOT NULL,
    has_sensitive_data boolean NOT NULL,
    document_review_status text NOT NULL,
    last_reviewed_at timestamp with time zone,
    notes text,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_data_incidents (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    severity text NOT NULL,
    status text NOT NULL,
    asset_id uuid,
    assigned_to text,
    detected_at timestamp with time zone NOT NULL,
    resolved_at timestamp with time zone,
    actions_taken text,
    evidence_storage_path text,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_data_requests (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    request_type text NOT NULL,
    status text NOT NULL,
    asset_id uuid,
    requested_by text,
    reason text NOT NULL,
    scope_description text,
    scheduled_for timestamp with time zone,
    approved_by uuid,
    approved_at timestamp with time zone,
    completed_at timestamp with time zone,
    evidence_storage_path text,
    result_summary text,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_demo_operators (
    id uuid NOT NULL,
    email text NOT NULL,
    full_name text NOT NULL,
    active boolean NOT NULL,
    access_mode text NOT NULL,
    demo_tenant_id uuid,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_ip_access_rules (
    id uuid NOT NULL,
    tenant_id uuid,
    label text NOT NULL,
    mode text NOT NULL,
    network cidr NOT NULL,
    active boolean NOT NULL,
    priority integer NOT NULL,
    expires_at timestamp with time zone,
    notes text,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_onboarding_deliveries (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    recipient_name text,
    recipient_email text NOT NULL,
    subject text NOT NULL,
    status text NOT NULL,
    provider text,
    error_message text,
    sent_at timestamp with time zone,
    created_by_email text,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_onboarding_profiles (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    contact_name text,
    primary_email text,
    alternate_email text,
    access_path text,
    help_path text,
    manual_url text,
    support_email text,
    support_phone text,
    support_whatsapp text,
    support_hours text,
    support_url text,
    provider_legal_name text,
    provider_rut text,
    bank_name text,
    account_type text,
    account_number text,
    account_holder text,
    account_holder_rut text,
    billing_email text,
    billing_legal_notice text,
    updated_by_email text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_plans (
    id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    description text,
    max_users integer,
    feature_keys jsonb NOT NULL,
    active boolean NOT NULL,
    sort_order integer NOT NULL,
    created_at timestamp with time zone NOT NULL,
    default_view text NOT NULL,
    storage_limit_bytes bigint);

CREATE TABLE public.saas_public_landing_settings (
    singleton boolean NOT NULL,
    enabled boolean NOT NULL,
    hero_title text NOT NULL,
    hero_description text NOT NULL,
    primary_cta_label text NOT NULL,
    whatsapp_phone text NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    updated_by uuid);

CREATE TABLE public.saas_tenant_contacts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    full_name text NOT NULL,
    job_title text,
    email text NOT NULL,
    phone text,
    whatsapp text,
    contact_type text NOT NULL,
    is_primary boolean NOT NULL,
    can_authorize_changes boolean NOT NULL,
    can_view_data boolean NOT NULL,
    verified_at timestamp with time zone,
    status text NOT NULL,
    created_by uuid,
    updated_by uuid,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_tenant_contracts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    title text NOT NULL,
    contract_url text NOT NULL,
    status text NOT NULL,
    counterparty_name text,
    counterparty_rut text,
    signed_at date,
    expires_at date,
    notes text,
    metadata jsonb NOT NULL,
    created_by_email text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_tenant_deployments (
    tenant_id uuid NOT NULL,
    status text NOT NULL,
    reason text,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_tenant_feature_overrides (
    tenant_id uuid NOT NULL,
    feature_key text NOT NULL,
    enabled boolean NOT NULL,
    reason text,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.saas_tenant_subscriptions (
    tenant_id uuid NOT NULL,
    status text NOT NULL,
    plan text NOT NULL,
    due_date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    plan_id uuid);

CREATE TABLE public.saas_tenant_usage_daily (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    usage_date date NOT NULL,
    active_users integer NOT NULL,
    records_count bigint NOT NULL,
    files_count bigint NOT NULL,
    storage_bytes bigint NOT NULL,
    processing_jobs integer NOT NULL,
    imports_count integer NOT NULL,
    exports_count integer NOT NULL,
    api_calls integer NOT NULL,
    webhook_calls integer NOT NULL,
    processing_errors integer NOT NULL,
    plan_storage_limit_bytes bigint,
    calculated_at timestamp with time zone NOT NULL,
    usage_breakdown jsonb NOT NULL);

CREATE TABLE public.salary_advances (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.security_alerts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.security_breach_reports (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    title text,
    description text,
    breach_detected_at timestamp with time zone,
    breach_occurred_at timestamp with time zone,
    affected_subjects_count integer,
    affected_data_types text[],
    severity text,
    csirt_notified_at timestamp with time zone,
    csirt_deadline timestamp with time zone,
    subjects_notified_at timestamp with time zone,
    subjects_deadline timestamp with time zone,
    containment_measures text,
    investigation_notes text,
    resolution_notes text,
    created_by_email text);

CREATE TABLE public.security_talks (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.shift_assignments (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    shift_definition_id uuid,
    shift_name text NOT NULL,
    duration_type text NOT NULL,
    start_date date NOT NULL,
    end_date date,
    swap_with_rut text,
    change_reason text,
    assigned_by_email text NOT NULL,
    active boolean NOT NULL,
    days_of_week integer[]);

CREATE TABLE public.shift_change_logs (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    old_shift_name text,
    new_shift_name text,
    old_duration_type text,
    new_duration_type text,
    old_end_date date,
    new_end_date date,
    change_type text NOT NULL,
    swap_with_rut text);

CREATE TABLE public.shift_definitions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    cycle text NOT NULL,
    start_time time without time zone,
    end_time time without time zone,
    color text,
    active boolean NOT NULL);

CREATE TABLE public.suppliers (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    rut text,
    contact_name text,
    contact_email text,
    contact_phone text,
    category text,
    payment_terms text,
    is_active boolean,
    notes text);

CREATE TABLE public.system_config (
    key text NOT NULL,
    tenant_id uuid NOT NULL,
    value text NOT NULL,
    description text,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.tenant_branding (
    tenant_id uuid NOT NULL,
    company_name text NOT NULL,
    logo_url text NOT NULL,
    color_theme text NOT NULL,
    glass_opacity text NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    landing_enabled boolean NOT NULL,
    landing_cta_label text NOT NULL,
    visual_assets jsonb NOT NULL);

CREATE TABLE public.tenant_memberships (
    tenant_id uuid NOT NULL,
    user_email text NOT NULL,
    role text NOT NULL,
    active boolean NOT NULL,
    permissions jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.tenant_role_permission_templates (
    tenant_id uuid NOT NULL,
    role text NOT NULL,
    permissions jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.tenant_settings (
    tenant_id uuid NOT NULL,
    plan text NOT NULL,
    modules jsonb NOT NULL,
    max_users integer,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    default_view text NOT NULL);

CREATE TABLE public.tenants (
    id uuid NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    active boolean NOT NULL,
    status text NOT NULL,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.training_attendance (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.trainings_ds44 (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    topic text NOT NULL,
    hours numeric NOT NULL,
    trainer text NOT NULL,
    date date NOT NULL,
    attendees_rut_list text[] NOT NULL,
    completed_hours numeric NOT NULL,
    created_at timestamp with time zone NOT NULL);

CREATE TABLE public.treasury_transactions (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    amount numeric NOT NULL,
    transaction_type text,
    status text,
    transaction_date date NOT NULL,
    notes text,
    data jsonb NOT NULL,
    created_at timestamp with time zone NOT NULL,
    invoice_file_path text,
    supplier_id uuid,
    category text,
    type text,
    description text,
    payment_method text,
    invoice_number text,
    created_by text);

CREATE TABLE public.user_tenant_context (
    user_email text NOT NULL,
    tenant_id uuid,
    updated_at timestamp with time zone NOT NULL);

CREATE TABLE public.vacation_balances (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    days_available numeric,
    year integer,
    used_days numeric,
    remaining_days numeric,
    total_days numeric,
    carryover_days numeric);

CREATE TABLE public.vacation_requests (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    start_date date,
    end_date date,
    notes text,
    approved_by_email text,
    approved_at timestamp with time zone,
    days_requested integer,
    year integer);

CREATE TABLE public.worker_bank_accounts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    bank_name text,
    account_type text,
    account_number text,
    holder_name text,
    holder_rut text,
    email_for_payments text,
    is_active boolean);

CREATE TABLE public.worker_discounts (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.worker_documents (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.worker_payment_statements (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL);

CREATE TABLE public.worker_requests (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    worker_rut text,
    name text,
    label text,
    status text,
    amount numeric NOT NULL,
    date date,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    data jsonb NOT NULL,
    category text,
    subject text,
    message text,
    validity text,
    validity_note text,
    admin_reply text,
    replied_by_email text,
    replied_at timestamp with time zone);

CREATE TABLE public.workers (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    rut text NOT NULL,
    full_name text NOT NULL,
    "position" text NOT NULL,
    shift_cycle text NOT NULL,
    contract_status text NOT NULL,
    status text NOT NULL,
    contract_type text,
    phone text,
    email text,
    address text,
    birth_date date,
    hire_date date,
    contract_start_date date,
    contract_end_date date,
    base_salary numeric NOT NULL,
    hourly_rate numeric NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    department_id uuid,
    nombres text,
    apellidos text,
    occupational_exam_exp_date date,
    driver_license_exp_date date,
    irl_signed_date date,
    contract_url text,
    emergency_contact_name text,
    emergency_contact_phone text,
    afp text,
    health_insurance text,
    nationality text,
    notes text,
    photo_url text,
    overtime_rate numeric,
    meal_allowance numeric,
    mobility_allowance numeric,
    afp_rate numeric,
    health_rate numeric,
    bonus_target numeric,
    reports_to text);


-- 3. Funciones y procedimientos de la aplicación (referencias mutuas; se crean todas antes de usarse)
SET LOCAL check_function_bodies = false;
CREATE OR REPLACE FUNCTION private.attendance_summary_unchecked(_tenant uuid, _rut text, _start date, _end date)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
WITH marks AS (
  SELECT q.id, q.scan_type, q.server_received_at,
         (q.server_received_at AT TIME ZONE 'America/Santiago')::date AS local_date
    FROM public.qr_scan_events AS q
   WHERE q.tenant_id = _tenant
     AND regexp_replace(upper(q.worker_rut), '[.[:space:]-]', '', 'g') =
         regexp_replace(upper(_rut), '[.[:space:]-]', '', 'g')
     AND q.server_received_at IS NOT NULL
     AND q.scan_date BETWEEN (_start - 1) AND (_end + 1)
), entries AS (
  SELECT e.id, e.local_date AS work_date, e.server_received_at AS started_at
   FROM marks AS e
   WHERE e.scan_type = 'entrada'
     AND e.local_date BETWEEN (_start - 1) AND _end
), sessions AS (
  SELECT e.work_date, e.started_at,
         exit_mark.ended_at,
         coalesce(breaks.pause_seconds, 0)::numeric AS pause_seconds,
         CASE
           WHEN exit_mark.ended_at IS NULL OR exit_mark.ended_at > e.started_at + interval '24 hours' THEN 0::numeric
           ELSE greatest(extract(epoch FROM (exit_mark.ended_at - e.started_at))::numeric - coalesce(breaks.pause_seconds, 0), 0::numeric)
         END AS worked_seconds,
         (exit_mark.ended_at IS NULL OR exit_mark.ended_at > e.started_at + interval '24 hours') AS incomplete
    FROM entries AS e
    LEFT JOIN LATERAL (
      SELECT min(x.server_received_at) AS ended_at
        FROM marks AS x
       WHERE x.scan_type = 'salida'
         AND x.server_received_at > e.started_at
         AND NOT EXISTS (
           SELECT 1 FROM marks AS next_entry
            WHERE next_entry.scan_type = 'entrada'
              AND next_entry.server_received_at > e.started_at
              AND next_entry.server_received_at < x.server_received_at
         )
    ) AS exit_mark ON true
    LEFT JOIN LATERAL (
      SELECT sum(extract(epoch FROM (pause_end.ended_at - pause_start.server_received_at))::numeric) AS pause_seconds
        FROM marks AS pause_start
        JOIN LATERAL (
          SELECT min(p.server_received_at) AS ended_at
            FROM marks AS p
           WHERE p.scan_type = 'almuerzo_termino'
             AND p.server_received_at > pause_start.server_received_at
             AND p.server_received_at < exit_mark.ended_at
             AND NOT EXISTS (
               SELECT 1 FROM marks AS next_pause
                WHERE next_pause.scan_type = 'almuerzo_inicio'
                  AND next_pause.server_received_at > pause_start.server_received_at
                  AND next_pause.server_received_at < p.server_received_at
             )
        ) AS pause_end ON pause_end.ended_at IS NOT NULL
       WHERE pause_start.scan_type = 'almuerzo_inicio'
         AND pause_start.server_received_at > e.started_at
         AND pause_start.server_received_at < exit_mark.ended_at
    ) AS breaks ON true
), session_days AS (
  SELECT work_date,
         count(*) AS session_count,
         count(*) FILTER (WHERE incomplete) AS incomplete_sessions,
         min(started_at) AS first_entry,
         max(ended_at) AS last_exit,
         sum(pause_seconds) AS pause_seconds,
         sum(worked_seconds) AS worked_seconds
    FROM sessions
   GROUP BY work_date
), mark_days AS (
  SELECT local_date AS work_date,
         count(*) AS marks,
         min(server_received_at) FILTER (WHERE scan_type = 'entrada') AS first_entry,
         max(server_received_at) FILTER (WHERE scan_type = 'salida') AS last_exit
    FROM marks
   WHERE local_date BETWEEN _start AND _end
   GROUP BY local_date
), paired_exit_days AS (
  SELECT (ended_at AT TIME ZONE 'America/Santiago')::date AS work_date,
         count(*) AS paired_exits
    FROM sessions
   WHERE ended_at IS NOT NULL
     AND (ended_at AT TIME ZONE 'America/Santiago')::date BETWEEN _start AND _end
   GROUP BY (ended_at AT TIME ZONE 'America/Santiago')::date
), date_keys AS (
  SELECT work_date FROM mark_days
  UNION
  SELECT work_date FROM session_days WHERE work_date BETWEEN _start AND _end
), details AS (
  SELECT d.work_date,
         coalesce(md.marks, 0) AS marks,
         coalesce(sd.first_entry, md.first_entry) AS first_entry,
         coalesce(sd.last_exit, md.last_exit) AS last_exit,
         coalesce(sd.pause_seconds, 0) AS pause_seconds,
         coalesce(sd.worked_seconds, 0) AS worked_seconds,
         coalesce(sd.incomplete_sessions, 0) > 0
           OR (md.marks > 0 AND sd.session_count IS NULL
               AND md.first_entry IS NULL AND coalesce(ped.paired_exits, 0) = 0) AS incomplete
    FROM date_keys AS d
    LEFT JOIN mark_days AS md USING (work_date)
    LEFT JOIN session_days AS sd USING (work_date)
    LEFT JOIN paired_exit_days AS ped USING (work_date)
)
SELECT jsonb_build_object(
  'dias_con_marca', (SELECT count(*) FROM mark_days),
  'marcas', (SELECT coalesce(sum(marks), 0) FROM mark_days),
  'horas_trabajadas', round((
    SELECT coalesce(sum(worked_seconds), 0) FROM session_days
     WHERE work_date BETWEEN _start AND _end
  ) / 3600.0, 2),
  'dias_incompletos', (SELECT count(*) FROM details WHERE incomplete),
  'detalle', coalesce((
    SELECT jsonb_agg(jsonb_build_object(
      'fecha', work_date,
      'entrada', first_entry,
      'salida', last_exit,
      'pausa_segundos', pause_seconds,
      'marcas', marks,
      'segundos_trabajados', worked_seconds,
      'incompleto', incomplete
    ) ORDER BY work_date)
    FROM details
  ), '[]'::jsonb)
)
$function$;

CREATE OR REPLACE FUNCTION private.block_delete()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$ begin raise exception 'Records are immutable' using errcode='55000'; end $function$;

CREATE OR REPLACE FUNCTION private.qr_scan_events_seal()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_sync record;
  v_prev text;
  v_local timestamp;
  v_sequence bigint;
BEGIN
  new.server_received_at := clock_timestamp();
  v_local := new.server_received_at AT TIME ZONE 'America/Santiago';
  new.scan_date := v_local::date;
  new.scan_time := to_char(v_local, 'HH24:MI:SS');
  new.date := v_local::date;

  SELECT offset_ms, source INTO v_sync
    FROM public.attendance_time_sync
   WHERE error IS NULL
     AND checked_at > new.server_received_at - interval '15 minutes'
   ORDER BY checked_at DESC
   LIMIT 1;
  new.official_offset_ms := v_sync.offset_ms;
  new.time_source := coalesce(v_sync.source, 'SERVER_UNSYNCED');
  new.time_within_tolerance := v_sync.offset_ms IS NOT NULL
    AND abs(v_sync.offset_ms) <= public.attendance_time_tolerance_ms();
  new.receipt_code := upper(encode(extensions.gen_random_bytes(6), 'hex'));

  PERFORM pg_advisory_xact_lock(hashtext('qr_chain:' || coalesce(new.tenant_id::text, '')));
  SELECT coalesce(max(chain_sequence), 0) + 1
    INTO v_sequence
    FROM public.qr_scan_events
   WHERE tenant_id IS NOT DISTINCT FROM new.tenant_id
     AND row_hash IS NOT NULL;
  SELECT row_hash INTO v_prev
    FROM public.qr_scan_events
   WHERE tenant_id IS NOT DISTINCT FROM new.tenant_id
     AND row_hash IS NOT NULL
   ORDER BY chain_sequence DESC NULLS LAST, server_received_at DESC, id DESC
   LIMIT 1;

  new.chain_sequence := v_sequence;
  new.prev_hash := coalesce(v_prev, 'GENESIS');
  new.row_hash := encode(extensions.digest(concat_ws('|', new.prev_hash, new.id, new.tenant_id,
    new.worker_rut, new.scan_type,
    to_char(new.server_received_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US'),
    new.latitude, new.longitude, new.receipt_code), 'sha256'), 'hex');
  RETURN new;
END;
$function$;

CREATE OR REPLACE FUNCTION private.rectification_seal()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  v_prev text;
BEGIN
  IF TG_OP = 'INSERT' THEN
    NEW.status := 'pendiente';
    NEW.worker_response_at := NULL;
    NEW.worker_comment := NULL;
    NEW.worker_ip := NULL;
    NEW.response_hash := NULL;
    NEW.requested_by := public.current_user_email();
    NEW.created_at := pg_catalog.now();

    PERFORM pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtext('rect_chain:' || NEW.tenant_id::text)
    );
    SELECT r.row_hash
      INTO v_prev
      FROM public.attendance_rectifications AS r
      WHERE r.tenant_id = NEW.tenant_id
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT 1;

    NEW.prev_hash := COALESCE(v_prev, 'GENESIS');
    NEW.row_hash := pg_catalog.encode(
      extensions.digest(
        pg_catalog.concat_ws(
          '|', NEW.prev_hash, NEW.id, NEW.tenant_id, NEW.scan_event_id, NEW.worker_rut,
          NEW.proposed_scan_type, NEW.proposed_at, NEW.reason, NEW.requested_by, NEW.created_at
        ),
        'sha256'
      ),
      'hex'
    );
    RETURN NEW;
  END IF;

  IF OLD.status IS DISTINCT FROM 'pendiente'
    OR pg_catalog.current_setting('bjsig.rect_response', true) IS DISTINCT FROM 'on'
    OR NEW.id IS DISTINCT FROM OLD.id
    OR NEW.tenant_id IS DISTINCT FROM OLD.tenant_id
    OR NEW.scan_event_id IS DISTINCT FROM OLD.scan_event_id
    OR NEW.worker_rut IS DISTINCT FROM OLD.worker_rut
    OR NEW.proposed_scan_type IS DISTINCT FROM OLD.proposed_scan_type
    OR NEW.proposed_at IS DISTINCT FROM OLD.proposed_at
    OR NEW.reason IS DISTINCT FROM OLD.reason
    OR NEW.requested_by IS DISTINCT FROM OLD.requested_by
    OR NEW.prev_hash IS DISTINCT FROM OLD.prev_hash
    OR NEW.row_hash IS DISTINCT FROM OLD.row_hash
    OR NEW.created_at IS DISTINCT FROM OLD.created_at
    OR OLD.worker_response_at IS NOT NULL
    OR OLD.response_hash IS NOT NULL
    OR (NEW.status IS DISTINCT FROM 'aceptada' AND NEW.status IS DISTINCT FROM 'rechazada')
    OR NEW.worker_response_at IS NULL
    OR NEW.response_hash IS NULL
    OR (NEW.worker_comment IS NOT NULL AND pg_catalog.length(NEW.worker_comment) > 1000)
    OR NEW.worker_ip IS NOT NULL THEN
    RAISE EXCEPTION 'Rectifications are immutable except for one recorded worker response'
      USING ERRCODE = '55000';
  END IF;

  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION private.validate_attendance_rectification_scan_event()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  v_event_tenant_id uuid;
  v_event_worker_rut text;
  v_new_worker_rut text;
  v_event_worker_rut_normalized text;
BEGIN
  IF NEW.scan_event_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT q.tenant_id, q.worker_rut
    INTO v_event_tenant_id, v_event_worker_rut
    FROM public.qr_scan_events AS q
    WHERE q.id = NEW.scan_event_id;

  v_new_worker_rut := NULLIF(
    pg_catalog.regexp_replace(pg_catalog.upper(pg_catalog.btrim(NEW.worker_rut)), '[.[:space:]-]', '', 'g'),
    ''
  );
  v_event_worker_rut_normalized := NULLIF(
    pg_catalog.regexp_replace(pg_catalog.upper(pg_catalog.btrim(v_event_worker_rut)), '[.[:space:]-]', '', 'g'),
    ''
  );

  IF NOT FOUND
    OR NEW.tenant_id IS DISTINCT FROM v_event_tenant_id
    OR v_new_worker_rut IS NULL
    OR v_event_worker_rut_normalized IS NULL
    OR v_new_worker_rut IS DISTINCT FROM v_event_worker_rut_normalized THEN
    RAISE EXCEPTION 'scan_event_id does not match the tenant and worker on this rectification'
      USING ERRCODE = '23514';
  END IF;

  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION private.validate_daily_shift_write()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_worker_rut text;
BEGIN
  IF auth.uid() IS NOT NULL THEN
    IF NOT public.attendance_actor_can_write() THEN
      RAISE EXCEPTION 'ATTENDANCE_WRITE_NOT_ALLOWED' USING errcode = '42501';
    END IF;
    IF new.tenant_id IS DISTINCT FROM public.current_tenant_id() THEN
      RAISE EXCEPTION 'ATTENDANCE_TENANT_MISMATCH' USING errcode = '42501';
    END IF;
  END IF;

  IF new.attendance_status IS NULL OR new.attendance_status NOT IN
     ('Presente', 'Ausente', 'Licencia', 'Permiso', 'Descanso') THEN
    RAISE EXCEPTION 'INVALID_ATTENDANCE_STATUS' USING errcode = '23514';
  END IF;
  IF new.calculated_hht IS NULL OR new.calculated_hht < 0 OR new.calculated_hht > 24 THEN
    RAISE EXCEPTION 'INVALID_ATTENDANCE_HOURS' USING errcode = '23514';
  END IF;
  IF new.worker_rut IS NULL OR new.date IS NULL THEN
    RAISE EXCEPTION 'WORKER_AND_DATE_REQUIRED' USING errcode = '22023';
  END IF;

  SELECT w.rut INTO v_worker_rut
    FROM public.workers AS w
   WHERE w.tenant_id = new.tenant_id
     AND regexp_replace(upper(w.rut), '[.[:space:]-]', '', 'g') =
         regexp_replace(upper(new.worker_rut), '[.[:space:]-]', '', 'g')
   LIMIT 1;
  IF v_worker_rut IS NULL THEN
    RAISE EXCEPTION 'WORKER_NOT_FOUND_IN_TENANT' USING errcode = '22023';
  END IF;
  new.worker_rut := v_worker_rut;
  RETURN new;
END;
$function$;

CREATE OR REPLACE FUNCTION private.validate_qr_attendance_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_worker_rut text;
  v_capture_date date;
BEGIN
  IF auth.uid() IS NOT NULL THEN
    IF NOT public.attendance_actor_can_write() THEN
      RAISE EXCEPTION 'ATTENDANCE_WRITE_NOT_ALLOWED' USING errcode = '42501';
    END IF;
    IF new.tenant_id IS DISTINCT FROM public.current_tenant_id() THEN
      RAISE EXCEPTION 'ATTENDANCE_TENANT_MISMATCH' USING errcode = '42501';
    END IF;
  END IF;

  IF new.scan_type IS NULL OR new.scan_type NOT IN (
    'entrada', 'salida', 'almuerzo_inicio', 'almuerzo_termino', 'terreno_salida', 'terreno_llegada'
  ) THEN
    RAISE EXCEPTION 'INVALID_QR_ATTENDANCE_EVENT_TYPE' USING errcode = '23514';
  END IF;
  IF new.worker_rut IS NULL OR length(trim(new.worker_rut)) = 0 THEN
    RAISE EXCEPTION 'WORKER_REQUIRED' USING errcode = '22023';
  END IF;

  SELECT w.rut
    INTO v_worker_rut
    FROM public.workers AS w
   WHERE w.tenant_id = new.tenant_id
     AND regexp_replace(upper(w.rut), '[.[:space:]-]', '', 'g') =
         regexp_replace(upper(new.worker_rut), '[.[:space:]-]', '', 'g')
     AND coalesce(w.status, 'ACTIVO') <> 'INACTIVO'
     AND coalesce(w.contract_status, 'Vigente') <> 'Desvinculado'
   LIMIT 1;
  IF v_worker_rut IS NULL THEN
    RAISE EXCEPTION 'WORKER_NOT_FOUND_OR_INACTIVE' USING errcode = '22023';
  END IF;
  -- Canonicalize before the sealing trigger computes the immutable hash and
  -- before the captured-day duplicate check runs.
  new.worker_rut := v_worker_rut;
  new.captured_scan_date := coalesce(
    new.captured_scan_date,
    new.scan_date,
    (now() AT TIME ZONE 'America/Santiago')::date
  );
  new.captured_scan_time := coalesce(new.captured_scan_time, new.scan_time);
  v_capture_date := new.captured_scan_date;
  IF v_capture_date > (now() AT TIME ZONE 'America/Santiago')::date THEN
    RAISE EXCEPTION 'CAPTURE_DATE_CANNOT_BE_IN_FUTURE' USING errcode = '22023';
  END IF;

  -- Serialize the captured-day business key so concurrent and offline inserts
  -- cannot create duplicate marks even when their server receipt dates differ.
  PERFORM pg_advisory_xact_lock(hashtext(concat_ws('|',
    'qr_capture', new.tenant_id::text, new.worker_rut, v_capture_date::text, new.scan_type
  )));
  IF EXISTS (
    SELECT 1
      FROM public.qr_scan_events AS prior
     WHERE prior.tenant_id = new.tenant_id
       AND regexp_replace(upper(prior.worker_rut), '[.[:space:]-]', '', 'g') =
           regexp_replace(upper(new.worker_rut), '[.[:space:]-]', '', 'g')
       AND coalesce(prior.captured_scan_date, prior.scan_date) = v_capture_date
       AND prior.scan_type = new.scan_type
       AND prior.validated = true
  ) THEN
    RAISE EXCEPTION 'DUPLICATE_QR_ATTENDANCE_MARK' USING errcode = '23505';
  END IF;

  IF (new.latitude IS NULL) <> (new.longitude IS NULL)
     OR (new.latitude IS NOT NULL AND (new.latitude < -90 OR new.latitude > 90))
     OR (new.longitude IS NOT NULL AND (new.longitude < -180 OR new.longitude > 180))
     OR (new.gps_accuracy IS NOT NULL AND (new.gps_accuracy < 0 OR new.gps_accuracy > 100000)) THEN
    RAISE EXCEPTION 'INVALID_GPS_ATTENDANCE_DATA' USING errcode = '22023';
  END IF;
  new.gps_missing := new.latitude IS NULL;
  new.validated := true;

  IF new.captured_scan_time IS NOT NULL AND length(new.captured_scan_time) > 64 THEN
    RAISE EXCEPTION 'INVALID_CAPTURED_SCAN_TIME' USING errcode = '22023';
  END IF;
  RETURN new;
END;
$function$;

CREATE OR REPLACE FUNCTION public.acknowledge_saas_notification(_notification_id uuid)
 RETURNS saas_customer_notifications
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare result public.saas_customer_notifications; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; update public.saas_customer_notifications set read_at=coalesce(read_at,now()),read_by=coalesce(read_by,auth.uid()) where id=_notification_id and tenant_id=public.current_tenant_id() returning * into result; if result.id is null then raise exception 'NOTIFICATION_NOT_FOUND' using errcode='P0002'; end if; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.apply_saas_plan(_tenant_id uuid, _plan_id uuid, _reason text DEFAULT NULL::text)
 RETURNS TABLE(tenant_id uuid, role text, permissions jsonb, plan_id uuid, plan_code text, plan_features jsonb, overrides jsonb, effective_modules jsonb, default_view text, max_users integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
declare selected_plan public.saas_plans; existing_settings public.tenant_settings;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if;
  if not exists (select 1 from public.tenants t where t.id = _tenant_id and t.active) then raise exception 'TENANT_NOT_FOUND' using errcode = '22023'; end if;
  select * into selected_plan from public.saas_plans p where p.id = _plan_id and p.active;
  if selected_plan.id is null then raise exception 'PLAN_NOT_FOUND_OR_INACTIVE' using errcode = '22023'; end if;
  select * into existing_settings from public.tenant_settings where tenant_settings.tenant_id = _tenant_id;
  insert into public.saas_tenant_subscriptions (tenant_id, plan_id, plan, status, updated_at) values (_tenant_id, selected_plan.id, selected_plan.code, 'active', now()) on conflict (tenant_id) do update set plan_id = excluded.plan_id, plan = excluded.plan, status = 'active', updated_at = now();
  insert into public.tenant_settings (tenant_id, plan, modules, max_users, default_view, updated_at) values (_tenant_id, selected_plan.code, selected_plan.feature_keys, selected_plan.max_users, coalesce(existing_settings.default_view, selected_plan.default_view, 'dashboard'), now()) on conflict (tenant_id) do update set plan = excluded.plan, modules = excluded.modules, max_users = excluded.max_users, updated_at = now();
  return query select * from public.get_effective_tenant_access(_tenant_id);
exception when others then
  if sqlstate in ('42501', '22023') then raise; end if;
  raise exception 'PERSISTENCE_ERROR:%', sqlerrm using errcode = 'P0001';
end;
$function$;

CREATE OR REPLACE FUNCTION public.apply_shift_assignment(_worker_rut text, _shift_definition_id uuid, _duration_type text, _start_date date, _end_date date DEFAULT NULL::date, _swap_with_rut text DEFAULT NULL::text, _reason text DEFAULT NULL::text, _days_of_week integer[] DEFAULT NULL::integer[])
 RETURNS TABLE(assignment shift_assignments, change_log shift_change_logs)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare tenant uuid := public.current_tenant_id(); old_row public.shift_assignments; result_assignment public.shift_assignments; result_log public.shift_change_logs; change_kind text; clean_worker text := trim(_worker_rut); clean_swap text := nullif(trim(coalesce(_swap_with_rut,'')), ''); begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if tenant is null then raise exception 'TENANT_CONTEXT_REQUIRED' using errcode='42501'; end if; if not public.shift_actor_can_write() then raise exception 'SHIFT_WRITE_NOT_ALLOWED' using errcode='42501'; end if; if clean_worker='' then raise exception 'WORKER_REQUIRED' using errcode='22023'; end if; if not exists (select 1 from public.workers w where w.tenant_id=tenant and w.rut=clean_worker and coalesce(w.status,'ACTIVO') <> 'INACTIVO' and coalesce(w.contract_status,'Vigente') <> 'Desvinculado') then raise exception 'WORKER_NOT_FOUND_OR_INACTIVE' using errcode='22023'; end if; if not exists (select 1 from public.shift_definitions d where d.tenant_id=tenant and d.id=_shift_definition_id and d.active) then raise exception 'SHIFT_DEFINITION_NOT_ACTIVE' using errcode='22023'; end if; if _duration_type not in ('indefinido','temporal','semanal','mensual','personalizado') then raise exception 'SHIFT_DURATION_INVALID' using errcode='22023'; end if; if _end_date is not null and _end_date < _start_date then raise exception 'SHIFT_DATE_RANGE_INVALID' using errcode='22023'; end if; if clean_swap is not null and not exists (select 1 from public.workers w where w.tenant_id=tenant and w.rut=clean_swap and coalesce(w.status,'ACTIVO') <> 'INACTIVO' and coalesce(w.contract_status,'Vigente') <> 'Desvinculado') then raise exception 'SWAP_WORKER_NOT_FOUND_OR_INACTIVE' using errcode='22023'; end if; select * into old_row from public.shift_assignments where tenant_id=tenant and worker_rut=clean_worker and active for update; change_kind := case when old_row.id is null then 'creacion' when clean_swap is not null then 'intercambio' else 'modificacion' end; if old_row.id is null then insert into public.shift_assignments(tenant_id,worker_rut,shift_definition_id,shift_name,duration_type,start_date,end_date,swap_with_rut,change_reason,assigned_by_email,active,days_of_week) select tenant,clean_worker,_shift_definition_id,d.name,_duration_type,_start_date,_end_date,clean_swap,nullif(trim(_reason),''),public.current_user_email(),true,_days_of_week from public.shift_definitions d where d.tenant_id=tenant and d.id=_shift_definition_id returning * into result_assignment; else update public.shift_assignments a set shift_definition_id=_shift_definition_id, shift_name=d.name, duration_type=_duration_type, start_date=_start_date, end_date=_end_date, swap_with_rut=clean_swap, change_reason=nullif(trim(_reason),''), assigned_by_email=public.current_user_email(), active=true, days_of_week=_days_of_week, updated_at=now() from public.shift_definitions d where a.id=old_row.id and d.tenant_id=tenant and d.id=_shift_definition_id returning a.* into result_assignment; end if; insert into public.shift_change_logs(tenant_id,worker_rut,old_shift_name,new_shift_name,old_duration_type,new_duration_type,old_end_date,new_end_date,change_type,swap_with_rut,data) values(tenant,clean_worker,old_row.shift_name,result_assignment.shift_name,old_row.duration_type,result_assignment.duration_type,old_row.end_date,result_assignment.end_date,change_kind,clean_swap,jsonb_build_object('reason',nullif(trim(_reason),''),'changed_by_email',public.current_user_email(),'assignment_id',result_assignment.id,'duration_type',result_assignment.duration_type)) returning * into result_log; return query select result_assignment,result_log; end; $function$;

CREATE OR REPLACE FUNCTION public.attendance_actor_can_delete()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_tenant uuid := public.current_tenant_id();
  v_permissions jsonb := '{}'::jsonb;
BEGIN
  IF auth.uid() IS NULL OR v_tenant IS NULL OR coalesce(public.current_user_role(), 'guest') = 'worker' THEN
    RETURN false;
  END IF;
  IF public.is_platform_owner() THEN
    RETURN true;
  END IF;

  SELECT access.permissions
    INTO v_permissions
    FROM public.get_effective_tenant_access(v_tenant) AS access
    LIMIT 1;

  RETURN coalesce((v_permissions ->> 'can_delete_attendance')::boolean, false)
      OR coalesce((v_permissions ->> 'can_delete_shifts')::boolean, false);
EXCEPTION WHEN OTHERS THEN
  RETURN false;
END;
$function$;

CREATE OR REPLACE FUNCTION public.attendance_actor_can_write()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_tenant uuid := public.current_tenant_id();
  v_permissions jsonb := '{}'::jsonb;
BEGIN
  IF auth.uid() IS NULL OR v_tenant IS NULL OR coalesce(public.current_user_role(), 'guest') = 'worker' THEN
    RETURN false;
  END IF;
  IF public.is_platform_owner() THEN
    RETURN true;
  END IF;

  SELECT access.permissions
    INTO v_permissions
    FROM public.get_effective_tenant_access(v_tenant) AS access
    LIMIT 1;

  RETURN coalesce((v_permissions ->> 'can_edit_workers')::boolean, false);
EXCEPTION WHEN OTHERS THEN
  -- Fail closed if tenant context or effective permissions cannot be resolved.
  RETURN false;
END;
$function$;

CREATE OR REPLACE FUNCTION public.attendance_summary(_tenant uuid, _rut text, _start date, _end date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF _start IS NULL OR _end IS NULL OR _start > _end THEN
    RAISE EXCEPTION 'ATTENDANCE_RANGE_INVALID' USING errcode = '22023';
  END IF;
  IF NOT public.attendance_summary_authorized(_tenant, _rut) THEN
    RAISE EXCEPTION 'ATTENDANCE_SUMMARY_NOT_ALLOWED' USING errcode = '42501';
  END IF;
  RETURN private.attendance_summary_unchecked(_tenant, _rut, _start, _end);
END;
$function$;

CREATE OR REPLACE FUNCTION public.attendance_summary_authorized(_tenant uuid, _rut text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_access record;
  v_email text := public.current_user_email();
  v_is_superadmin boolean;
  v_is_developer boolean;
  v_requested_rut text := NULLIF(regexp_replace(upper(coalesce(_rut, '')), '[.[:space:]-]', '', 'g'), '');
  v_worker_rut text := NULLIF(regexp_replace(upper(coalesce(public.current_worker_rut(), '')), '[.[:space:]-]', '', 'g'), '');
BEGIN
  IF auth.uid() IS NULL OR _tenant IS NULL THEN
    RETURN false;
  END IF;
  IF v_requested_rut IS NULL THEN
    RETURN false;
  END IF;

  SELECT access.*
    INTO v_access
    FROM public.get_effective_tenant_access(_tenant) AS access
   LIMIT 1;

  IF v_access.tenant_id IS NULL THEN
    RETURN false;
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.allowed_emails a
     WHERE lower(a.email) = v_email AND a.active AND a.role = 'superadmin'
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
     WHERE lower(m.user_email) = v_email AND m.active AND m.role = 'superadmin'
  ) INTO v_is_superadmin;
  SELECT EXISTS (
    SELECT 1 FROM public.allowed_emails a
     WHERE lower(a.email) = v_email AND a.active AND a.role = 'developer'
  ) OR EXISTS (
    SELECT 1 FROM public.tenant_memberships m
     WHERE lower(m.user_email) = v_email AND m.active AND m.role = 'developer'
  ) INTO v_is_developer;

  IF v_is_superadmin THEN
    RETURN true;
  END IF;
  IF v_is_developer THEN
    RETURN EXISTS (
      SELECT 1 FROM public.tenant_memberships m
       WHERE lower(m.user_email) = v_email
         AND m.tenant_id = _tenant AND m.active AND m.role = 'developer'
    ) OR EXISTS (
      SELECT 1 FROM public.allowed_emails a
       WHERE lower(a.email) = v_email
         AND a.tenant_id = _tenant AND a.active AND a.role = 'developer'
    );
  END IF;

  IF public.current_tenant_id() IS DISTINCT FROM _tenant THEN
    RETURN false;
  END IF;

  IF v_access.role = 'worker' THEN
    RETURN v_worker_rut IS NOT NULL AND v_worker_rut = v_requested_rut;
  END IF;

  RETURN v_access.role IN (
    'developer', 'superadmin', 'admin', 'manager', 'prevencionista',
    'company_owner', 'human_resources'
  )
  OR coalesce((v_access.permissions ->> 'can_view_attendance')::boolean, false)
  OR coalesce((v_access.permissions ->> 'can_view_attendance_reports')::boolean, false);
EXCEPTION
  WHEN OTHERS THEN
    RETURN false;
END;
$function$;

CREATE OR REPLACE FUNCTION public.attendance_time_tolerance_ms()
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$ select 1000 $function$;

CREATE OR REPLACE FUNCTION public.attest_gps_session(p_latitude double precision, p_longitude double precision, p_accuracy_m double precision, p_captured_at timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_session_id uuid;
  v_headers jsonb;
  v_now timestamptz := now();
  v_is_new_session boolean;
begin
  if v_user_id is null then
    return jsonb_build_object('ok', false, 'code', 'AUTH_REQUIRED');
  end if;

  begin
    v_session_id := nullif(auth.jwt() ->> 'session_id', '')::uuid;
  exception when invalid_text_representation then
    return jsonb_build_object('ok', false, 'code', 'SESSION_REQUIRED');
  end;
  if v_session_id is null then
    return jsonb_build_object('ok', false, 'code', 'SESSION_REQUIRED');
  end if;

  if not public.gps_gate_enabled() then
    return jsonb_build_object('ok', false, 'code', 'GPS_GATE_DISABLED');
  end if;

  if p_latitude is null or p_longitude is null or p_accuracy_m is null or p_captured_at is null
    or p_latitude < -90 or p_latitude > 90
    or p_longitude < -180 or p_longitude > 180
    or p_accuracy_m < 0
    or p_accuracy_m::text in ('NaN', 'Infinity', '-Infinity')
    or p_captured_at < v_now - interval '2 minutes'
    or p_captured_at > v_now + interval '30 seconds'
  then
    v_headers := coalesce(nullif(current_setting('request.headers', true), '')::jsonb, '{}'::jsonb);
    insert into private.gps_capture_events (
      user_id, session_id, event_type, recorded_at, user_email,
      ip_address, user_agent, details
    ) values (
      v_user_id, v_session_id, 'rejected', v_now,
      auth.jwt() ->> 'email',
      coalesce(v_headers ->> 'cf-connecting-ip', v_headers ->> 'x-real-ip', split_part(v_headers ->> 'x-forwarded-for', ',', 1)),
      v_headers ->> 'user-agent',
      jsonb_build_object('reason', 'invalid_or_stale_capture')
    );

    return jsonb_build_object(
      'ok', false,
      'code', 'GPS_CAPTURE_INVALID',
      'message', 'La captura GPS falta, es inválida o tiene más de 2 minutos. Vuelve a capturarla.'
    );
  end if;

  v_headers := coalesce(nullif(current_setting('request.headers', true), '')::jsonb, '{}'::jsonb);
  select not exists (
    select 1 from private.gps_session_attestations as attestations
    where attestations.user_id = v_user_id and attestations.session_id = v_session_id
  ) into v_is_new_session;

  insert into private.gps_session_attestations (
    user_id, session_id, latitude, longitude, accuracy_m, captured_at,
    recorded_at, user_email, ip_address, user_agent
  ) values (
    v_user_id, v_session_id, p_latitude, p_longitude, p_accuracy_m, p_captured_at,
    v_now, auth.jwt() ->> 'email',
    coalesce(v_headers ->> 'cf-connecting-ip', v_headers ->> 'x-real-ip', split_part(v_headers ->> 'x-forwarded-for', ',', 1)),
    v_headers ->> 'user-agent'
  )
  on conflict (user_id, session_id) do update set
    latitude = excluded.latitude,
    longitude = excluded.longitude,
    accuracy_m = excluded.accuracy_m,
    captured_at = excluded.captured_at,
    recorded_at = excluded.recorded_at,
    user_email = excluded.user_email,
    ip_address = excluded.ip_address,
    user_agent = excluded.user_agent;

  if v_is_new_session then
    insert into private.gps_capture_events (
      user_id, session_id, event_type, captured_at, recorded_at,
      user_email, ip_address, user_agent
    ) values (
      v_user_id, v_session_id, 'captured', p_captured_at, v_now,
      auth.jwt() ->> 'email',
      coalesce(v_headers ->> 'cf-connecting-ip', v_headers ->> 'x-real-ip', split_part(v_headers ->> 'x-forwarded-for', ',', 1)),
      v_headers ->> 'user-agent'
    );
  end if;

  return jsonb_build_object('ok', true);
end;
$function$;

CREATE OR REPLACE FUNCTION public.calculate_tenant_usage(_tenant_id uuid)
 RETURNS TABLE(records_count bigint, storage_bytes bigint, files_count bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare table_row record; row_count bigint; row_bytes bigint; total_rows bigint := 0; total_bytes bigint := 0; total_files bigint := 0;
begin
 if auth.uid() is null or not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode='42501'; end if;
 if not exists(select 1 from public.tenants t where t.id=_tenant_id and t.active) then raise exception 'TENANT_NOT_ACTIVE' using errcode='42501'; end if;
 for table_row in select c.table_name from information_schema.columns c join information_schema.tables t on t.table_schema=c.table_schema and t.table_name=c.table_name where c.table_schema='public' and c.column_name='tenant_id' and t.table_type='BASE TABLE' and c.table_name not in ('saas_tenant_usage_daily','allowed_emails','tenant_memberships','tenant_settings','tenant_branding','tenant_role_permission_templates','user_tenant_context','system_config','active_tenant_sessions') loop
  execute format('select count(*)::bigint, coalesce(sum(pg_column_size(x)),0)::bigint from public.%I x where x.tenant_id=$1',table_row.table_name) into row_count,row_bytes using _tenant_id;
  total_rows := total_rows + coalesce(row_count,0); total_bytes := total_bytes + coalesce(row_bytes,0);
  if table_row.table_name in ('cloud_documents','worker_documents') then total_files := total_files + coalesce(row_count,0); end if;
 end loop;
 return query select total_rows,total_bytes,total_files;
end; $function$;

CREATE OR REPLACE FUNCTION public.calculate_tenant_usage_breakdown(_tenant_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ declare r record; row_count bigint; row_bytes bigint; result jsonb := '{}'::jsonb; begin if auth.uid() is null or not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode='42501'; end if; for r in select c.table_name from information_schema.columns c join information_schema.tables t on t.table_schema=c.table_schema and t.table_name=c.table_name where c.table_schema='public' and c.column_name='tenant_id' and t.table_type='BASE TABLE' and c.table_name not in ('saas_tenant_usage_daily','allowed_emails','tenant_memberships','tenant_settings','tenant_branding','tenant_role_permission_templates','user_tenant_context','system_config','active_tenant_sessions') loop execute format('select count(*)::bigint, coalesce(sum(pg_column_size(x)),0)::bigint from public.%I x where x.tenant_id=$1',r.table_name) into row_count,row_bytes using _tenant_id; if row_count > 0 then result := result || jsonb_build_object(r.table_name,jsonb_build_object('records',row_count,'bytes',row_bytes)); end if; end loop; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.check_allowed_email(p_email text)
 RETURNS TABLE(allowed boolean, is_worker boolean, is_platform_developer boolean)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ SELECT COALESCE(a.active, false), COALESCE(a.role = 'worker', false), COALESCE(a.role = 'developer', false) FROM public.allowed_emails a WHERE lower(a.email) = lower(trim(p_email)) LIMIT 1 $function$;

CREATE OR REPLACE FUNCTION public.check_login_rate_limit(p_identifier text, p_max_attempts integer DEFAULT 5, p_window_minutes integer DEFAULT 15)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select count(*) < p_max_attempts
  from public.login_attempts
  where identifier = p_identifier
    and success = false
    and created_at > now() - make_interval(mins => p_window_minutes);
$function$;

CREATE OR REPLACE FUNCTION public.cleanup_login_attempts()
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ DELETE FROM login_attempts WHERE created_at < now()-interval '1 day' $function$;

CREATE OR REPLACE FUNCTION public.clear_active_tenant()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if; delete from public.user_tenant_context where user_email = public.current_user_email(); end; $function$;

CREATE OR REPLACE FUNCTION public.compute_indicators(p_start_date date DEFAULT NULL::date, p_end_date date DEFAULT NULL::date)
 RETURNS TABLE(accident_count integer, accident_ctp_count integer, days_lost integer, days_charge integer, man_hours numeric, tf numeric, tg numeric, ia numeric, cumplimiento_ds44 numeric, cobertura_epp numeric, active_workers integer, total_workers integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ DECLARE v uuid:=current_tenant_id(); mh numeric:=0; aw integer:=0; tw integer:=0; ac integer:=0; ctp integer:=0; vdl integer:=0; vdc integer:=0; ew integer:=0; ph numeric:=0; eh numeric:=0; BEGIN IF NOT is_admin() OR v IS NULL THEN RAISE EXCEPTION 'Active tenant required'; END IF; SELECT count(*) FILTER(WHERE i.type='Accidente'),count(*) FILTER(WHERE i.type='Accidente' AND (i.category='CTP' OR i.category IS NULL)),coalesce(sum(i.days_lost),0),coalesce(sum(i.days_charge),0) INTO ac,ctp,vdl,vdc FROM incidents_ds44 i WHERE i.tenant_id=v AND (p_start_date IS NULL OR i.event_date>=p_start_date) AND (p_end_date IS NULL OR i.event_date<=p_end_date); SELECT count(*),count(*) FILTER(WHERE w.status='ACTIVO') INTO tw,aw FROM workers w WHERE w.tenant_id=v; SELECT coalesce(sum(s.calculated_hht),0) INTO mh FROM daily_shifts s WHERE s.tenant_id=v AND s.attendance_status='Presente' AND (p_start_date IS NULL OR s.date>=p_start_date) AND (p_end_date IS NULL OR s.date<=p_end_date); SELECT count(DISTINCT e.worker_rut) INTO ew FROM epp_logs e WHERE e.tenant_id=v AND e.condition='Bueno' AND e.digital_signature IS NOT NULL AND e.digital_signature<>''; SELECT coalesce(sum(h.planned_hours),0),coalesce(sum(h.executed_hours),0) INTO ph,eh FROM hhc_plan h WHERE h.tenant_id=v; IF mh=0 AND tw>0 THEN mh:=tw*22*8; END IF; RETURN QUERY SELECT ac,ctp,vdl,vdc,mh,CASE WHEN mh>0 THEN round(ctp*1000000/mh,2) ELSE 0 END,CASE WHEN mh>0 THEN round((vdl+vdc)*1000000/mh,2) ELSE 0 END,CASE WHEN aw>0 THEN round(ac*100.0/aw,2) ELSE 0 END,CASE WHEN ph>0 THEN round(eh/ph*100,2) ELSE 0 END,CASE WHEN aw>0 THEN round(ew*100.0/aw,2) ELSE 0 END,aw,tw; END $function$;

CREATE OR REPLACE FUNCTION public.compute_payroll_stats()
 RETURNS TABLE(total_payroll numeric, workers_count integer, items_count integer, periods_count integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ DECLARE v uuid:=current_tenant_id(); BEGIN IF NOT is_admin() OR v IS NULL THEN RAISE EXCEPTION 'Active tenant required'; END IF; RETURN QUERY SELECT coalesce(sum(i.net_pay),0),count(DISTINCT i.worker_rut)::integer,count(i.id)::integer,count(DISTINCT p.id)::integer FROM payroll_items i JOIN payroll_periods p ON p.id=i.period_id AND p.tenant_id=v WHERE i.tenant_id=v; END $function$;

CREATE OR REPLACE FUNCTION public.create_saas_tenant(_name text, _slug text, _owner_email text DEFAULT NULL::text, _owner_permissions jsonb DEFAULT '{}'::jsonb)
 RETURNS tenants
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$ declare result public.tenants; actor_role text; clean_name text := trim(_name); clean_slug text := lower(trim(_slug)); clean_owner text := lower(trim(coalesce(_owner_email,''))); begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; actor_role := coalesce(public.current_user_role(),'guest'); if actor_role not in ('superadmin','developer') then raise exception 'PLATFORM_ROLE_REQUIRED'; end if; if clean_name='' or clean_slug='' then raise exception 'TENANT_NAME_AND_SLUG_REQUIRED'; end if; insert into public.tenants(name,slug,active) values(clean_name,clean_slug,true) returning * into result; if clean_owner <> '' then insert into public.allowed_emails(email,role,active,permissions,tenant_id) values(clean_owner,'company_owner',true,coalesce(_owner_permissions,'{}'::jsonb),result.id) on conflict(email) do update set role='company_owner',active=true,permissions=excluded.permissions,tenant_id=excluded.tenant_id; insert into public.tenant_memberships(tenant_id,user_email,role,active,permissions) values(result.id,clean_owner,'company_owner',true,coalesce(_owner_permissions,'{}'::jsonb)) on conflict(user_email,tenant_id) do update set role=excluded.role,active=true,permissions=excluded.permissions; end if; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.current_tenant_id()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  SELECT coalesce(
    (SELECT c.tenant_id FROM public.user_tenant_context c JOIN public.tenants t ON t.id = c.tenant_id WHERE c.user_email = public.current_user_email() AND t.active AND coalesce(lower(t.status), '') <> 'cortada'),
    (SELECT a.tenant_id FROM public.allowed_emails a JOIN public.tenants t ON t.id = a.tenant_id WHERE lower(a.email) = public.current_user_email() AND a.active AND t.active AND coalesce(lower(t.status), '') <> 'cortada' AND a.tenant_id IS NOT NULL LIMIT 1)
  );
$function$;

CREATE OR REPLACE FUNCTION public.current_user_email()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT lower(coalesce(auth.jwt()->>'email','')) $function$;

CREATE OR REPLACE FUNCTION public.current_user_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT coalesce((SELECT a.role FROM allowed_emails a WHERE lower(a.email)=current_user_email() AND a.active LIMIT 1),'unknown') $function$;

CREATE OR REPLACE FUNCTION public.current_worker_rut()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT worker_rut FROM allowed_emails WHERE lower(email)=current_user_email() AND active LIMIT 1 $function$;

CREATE OR REPLACE FUNCTION public.deactivate_shift_assignment(_assignment_id uuid, _reason text DEFAULT NULL::text)
 RETURNS TABLE(assignment shift_assignments, change_log shift_change_logs)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare tenant uuid := public.current_tenant_id(); old_row public.shift_assignments; result_assignment public.shift_assignments; result_log public.shift_change_logs; end_date_value date := current_date; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if tenant is null then raise exception 'TENANT_CONTEXT_REQUIRED' using errcode='42501'; end if; if not public.shift_actor_can_write() then raise exception 'SHIFT_WRITE_NOT_ALLOWED' using errcode='42501'; end if; select * into old_row from public.shift_assignments where id=_assignment_id and tenant_id=tenant for update; if old_row.id is null then raise exception 'SHIFT_ASSIGNMENT_NOT_FOUND' using errcode='P0002'; end if; if not old_row.active then return query select old_row, null::public.shift_change_logs; return; end if; update public.shift_assignments set active=false,end_date=end_date_value,change_reason=nullif(trim(_reason),''),updated_at=now() where id=old_row.id returning * into result_assignment; insert into public.shift_change_logs(tenant_id,worker_rut,old_shift_name,new_shift_name,old_duration_type,new_duration_type,old_end_date,new_end_date,change_type,swap_with_rut,data) values(tenant,old_row.worker_rut,old_row.shift_name,null,old_row.duration_type,null,old_row.end_date,end_date_value,'desactivacion',null,jsonb_build_object('reason',nullif(trim(_reason),''),'changed_by_email',public.current_user_email(),'assignment_id',old_row.id)) returning * into result_log; return query select result_assignment,result_log; end; $function$;

CREATE OR REPLACE FUNCTION public.delete_worker_cascade(p_worker_rut text, p_tenant_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare v_clean_rut text; v_worker_id uuid; v_pass integer; r record; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if not public.is_admin() then raise exception 'Solo administradores pueden eliminar trabajadores'; end if; if p_tenant_id is null then raise exception 'tenant_id requerido'; end if; if p_tenant_id <> public.current_tenant_id() and not public.is_platform_owner() then raise exception 'No puede eliminar trabajadores fuera de la empresa activa'; end if; v_clean_rut := upper(regexp_replace(p_worker_rut, '[.\s-]', '', 'g')); select id into v_worker_id from public.workers where tenant_id=p_tenant_id and upper(regexp_replace(rut, '[.\s-]', '', 'g'))=v_clean_rut; if v_worker_id is null then raise exception 'Trabajador no encontrado en la empresa autorizada'; end if; for v_pass in 1..5 loop for r in select c.table_name from information_schema.columns c join information_schema.columns t on t.table_schema=c.table_schema and t.table_name=c.table_name and t.column_name='tenant_id' where c.table_schema='public' and c.column_name='worker_rut' and c.table_name<>'workers' loop begin execute format('delete from public.%I where tenant_id=$1 and upper(regexp_replace(worker_rut, ''[.\s-]'', '''', ''g''))=$2', r.table_name) using p_tenant_id,v_clean_rut; exception when foreign_key_violation then null; end; end loop; for r in select c.table_name from information_schema.columns c join information_schema.columns t on t.table_schema=c.table_schema and t.table_name=c.table_name and t.column_name='tenant_id' where c.table_schema='public' and c.column_name='worker_id' and c.table_name<>'workers' loop begin execute format('delete from public.%I where tenant_id=$1 and worker_id=$2', r.table_name) using p_tenant_id,v_worker_id; exception when foreign_key_violation then null; end; end loop; end loop; delete from public.workers where id=v_worker_id and tenant_id=p_tenant_id; end; $function$;

CREATE OR REPLACE FUNCTION public.dt_inspector_data(_kind text, _from date, _to date, _rut text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_tenant uuid := current_tenant_id(); v jsonb;
begin
  if not is_dt_inspector() then raise exception 'Not allowed' using errcode='42501'; end if;
  if _to - _from > 400 then raise exception 'Range too large'; end if;
  insert into activity_logs (tenant_id, user_email, action, entity, details)
  values (v_tenant, current_user_email(), 'dt.inspect', _kind, jsonb_build_object('from', _from, 'to', _to, 'rut', _rut));
  if _kind = 'marcas' then
    select coalesce(jsonb_agg(to_jsonb(q) - 'data' order by q.server_received_at), '[]') into v from (
      select id, worker_rut, name, scan_type, scan_date, scan_time, server_received_at, official_offset_ms, time_source, time_within_tolerance,
        latitude, longitude, gps_missing, receipt_code, row_hash, prev_hash, '{}'::jsonb data
      from qr_scan_events where tenant_id = v_tenant and scan_date between _from and _to
        and (_rut is null or regexp_replace(upper(worker_rut),'[.[:space:]-]','','g') = regexp_replace(upper(_rut),'[.[:space:]-]','','g'))) q;
  elsif _kind = 'rectificaciones' then
    select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at), '[]') into v from attendance_rectifications r
      where tenant_id = v_tenant and created_at::date between _from and _to and (_rut is null or r.worker_rut = _rut);
  elsif _kind = 'reportes' then
    select coalesce(jsonb_agg(to_jsonb(r) order by r.period_start), '[]') into v from attendance_reports r
      where tenant_id = v_tenant and period_start between _from and _to and (_rut is null or r.worker_rut = _rut);
  elsif _kind = 'turnos' then
    select coalesce(jsonb_agg(to_jsonb(s)), '[]') into v from shift_assignments s where tenant_id = v_tenant;
  else raise exception 'Bad kind'; end if;
  return v;
end $function$;

CREATE OR REPLACE FUNCTION public.enforce_gps_session_access()
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_claims jsonb;
  v_role text;
  v_path text;
begin
  v_claims := coalesce(
    nullif(current_setting('request.jwt.claims', true), '')::jsonb,
    '{}'::jsonb
  );
  v_role := coalesce(v_claims ->> 'role', nullif(current_setting('role', true), ''), '');

  if v_role <> 'authenticated' then
    return;
  end if;

  v_path := regexp_replace(
    ltrim(coalesce(current_setting('request.path', true), ''), '/'),
    '^(.*/)?rpc/',
    'rpc/'
  );
  v_path := rtrim(v_path, '/');
  if v_path = any (array[
    'rpc/gps_gate_enabled',
    'rpc/gps_session_is_verified',
    'rpc/attest_gps_session'
  ]) then
    return;
  end if;

  if not public.gps_gate_enabled() or public.gps_session_is_verified() then
    return;
  end if;

  raise sqlstate 'PGRST' using
    message = json_build_object(
      'code', 'GPS_REQUIRED',
      'message', 'A current GPS capture is required for this session.'
    )::text,
    detail = json_build_object(
      'status', 403,
      'status_text', 'Forbidden'
    )::text;
end;
$function$;

CREATE OR REPLACE FUNCTION public.epp_adjust_stock(p_item_id uuid, p_size_label text, p_delta integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare v uuid:=public.current_tenant_id(); n integer; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if v is null or not public.is_admin() then raise exception 'Active tenant required'; end if; insert into public.epp_stock(tenant_id,item_id,size_label,quantity) values(v,p_item_id,p_size_label,p_delta) on conflict do nothing; update public.epp_stock set quantity=quantity+p_delta where tenant_id=v and item_id=p_item_id and size_label=p_size_label returning quantity into n; if n is null or n<0 then raise exception 'Insufficient stock'; end if; return n; end; $function$;

CREATE OR REPLACE FUNCTION public.evaluate_saas_ip_access(_tenant_id uuid, _ip inet)
 RETURNS TABLE(allowed boolean, decision text, matched_rule_id uuid, reason text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$ declare matched public.saas_ip_access_rules%rowtype; has_whitelist boolean; begin if _ip is null then return query select false, 'deny'::text, null::uuid, 'IP observada ausente'::text; return; end if; select r.* into matched from public.saas_ip_access_rules r where r.active and (r.expires_at is null or r.expires_at > now()) and (r.tenant_id is null or r.tenant_id = _tenant_id) and r.mode = 'blacklist' and _ip <<= r.network order by r.priority asc, (r.tenant_id is not null) desc, r.created_at desc limit 1; if matched.id is not null then return query select false, 'blacklisted'::text, matched.id, format('IP incluida en %s', matched.label); return; end if; select exists(select 1 from public.saas_ip_access_rules r where r.active and (r.expires_at is null or r.expires_at > now()) and (r.tenant_id is null or r.tenant_id = _tenant_id) and r.mode = 'whitelist') into has_whitelist; if not has_whitelist then return query select true, 'allowed_by_default'::text, null::uuid, 'No existe whitelist activa para el alcance'; return; end if; select r.* into matched from public.saas_ip_access_rules r where r.active and (r.expires_at is null or r.expires_at > now()) and (r.tenant_id is null or r.tenant_id = _tenant_id) and r.mode = 'whitelist' and _ip <<= r.network order by r.priority asc, (r.tenant_id is not null) desc, r.created_at desc limit 1; if matched.id is not null then return query select true, 'whitelisted'::text, matched.id, format('IP permitida por %s', matched.label); end if; return query select false, 'not_whitelisted'::text, null::uuid, 'Existe whitelist activa, pero la IP no coincide'; end; $function$;

CREATE OR REPLACE FUNCTION public.fetch_platform_operators()
 RETURNS TABLE(id uuid, email text, active boolean, permissions jsonb, tenant_ids uuid[])
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if auth.uid() is null then
    raise exception 'AUTH_REQUIRED' using errcode = '42501';
  end if;
  if not public.is_platform_owner() then
    raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501';
  end if;

  return query
  select
    ae.id,
    ae.email,
    ae.active,
    coalesce(ae.permissions, '{}'::jsonb),
    coalesce(
      array_agg(tm.tenant_id order by tm.tenant_id)
        filter (where tm.tenant_id is not null and tm.active),
      '{}'::uuid[]
    )
  from public.allowed_emails ae
  left join public.tenant_memberships tm
    on lower(tm.user_email) = lower(ae.email)
   and tm.role = 'developer'
  where ae.role = 'developer'
    and ae.tenant_id is null
  group by ae.id, ae.email, ae.active, ae.permissions
  order by ae.email;
end;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_public_landing_settings()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select coalesce(
    (select s.visual_assets from public.public_landing_settings s where s.id = 1),
    '{}'::jsonb
  );
$function$;

CREATE OR REPLACE FUNCTION public.fetch_public_saas_landing()
 RETURNS TABLE(enabled boolean, hero_title text, hero_description text, primary_cta_label text, whatsapp_phone text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select
    settings.enabled,
    settings.hero_title,
    settings.hero_description,
    settings.primary_cta_label,
    settings.whatsapp_phone
  from public.saas_public_landing_settings as settings
  where settings.singleton = true
  limit 1;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_public_tenant_branding(_slug text)
 RETURNS TABLE(company_name text, logo_url text, color_theme text, glass_opacity text, visual_assets jsonb)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select coalesce(nullif(b.company_name,''), t.name), coalesce(b.logo_url,''), coalesce(nullif(b.color_theme,''),'blue'), coalesce(nullif(b.glass_opacity,''),'0.8'), coalesce(b.visual_assets,'{}'::jsonb)
  from public.tenants t left join public.tenant_branding b on b.tenant_id=t.id
  where t.active=true and lower(t.slug)=lower(trim(_slug)) limit 1;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_public_tenant_landing(_slug text)
 RETURNS TABLE(company_name text, logo_url text, color_theme text, visual_assets jsonb, landing_cta_label text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select
    coalesce(nullif(b.company_name, ''), t.name),
    coalesce(b.logo_url, ''),
    coalesce(nullif(b.color_theme, ''), 'blue'),
    coalesce(b.visual_assets, '{}'::jsonb),
    coalesce(nullif(b.landing_cta_label, ''), 'Acceder al portal')
  from public.tenants as t
  left join public.tenant_branding as b on b.tenant_id = t.id
  where lower(t.slug) = lower(trim(_slug))
    and t.active = true
    and coalesce(b.landing_enabled, true) = true
  limit 1;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_operational_events()
 RETURNS TABLE(action text, entity text, entity_label text, details jsonb, created_at timestamp with time zone, tenant_id uuid)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  SELECT
    coalesce(a.action, a.name) AS action,
    a.entity AS entity,
    coalesce(a.entity_label, a.label) AS entity_label,
    coalesce(a.details, a.data, '{}'::jsonb) AS details,
    a.created_at,
    a.tenant_id
  FROM public.activity_logs AS a
  WHERE public.is_platform_owner()
    AND a.tenant_id IS NOT NULL
  ORDER BY a.created_at DESC, a.id DESC
  LIMIT 200;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_plans()
 RETURNS TABLE(id uuid, code text, name text, description text, max_users integer, feature_keys jsonb)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT p.id,p.code,p.name,p.description,p.max_users,p.feature_keys FROM public.saas_plans p WHERE p.active=true AND public.is_platform_owner() ORDER BY p.sort_order; $function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_branding()
 RETURNS TABLE(tenant_id uuid, tenant_name text, company_name text, logo_url text, color_theme text, glass_opacity text, landing_enabled boolean, landing_cta_label text, visual_assets jsonb)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select t.id, t.name, coalesce(b.company_name, t.name), coalesce(b.logo_url, ''), coalesce(b.color_theme, 'blue'), coalesce(b.glass_opacity, '0.8'), coalesce(b.landing_enabled, true), coalesce(b.landing_cta_label, 'Solicitar una demo'), coalesce(b.visual_assets, '{}'::jsonb)
  from public.tenants t left join public.tenant_branding b on b.tenant_id=t.id
  where public.is_platform_owner() order by t.name;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_data_catalog(_tenant_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(tenant_id uuid, table_name text, row_count bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_catalog'
AS $function$
declare
  table_record record;
  target_tenant uuid;
  current_count bigint;
  caller_role text;
begin
  caller_role := coalesce(nullif(current_setting('role', true), ''), auth.role(), '');
  if caller_role <> 'service_role' and session_user <> 'postgres' then
    if coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) or not public.is_platform_owner() then
      raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501';
    end if;
  end if;

  for target_tenant in
    select t.id from public.tenants t where t.active and (_tenant_id is null or t.id = _tenant_id)
  loop
    for table_record in
      select c.relname::text as table_name
      from pg_catalog.pg_class c
      join pg_catalog.pg_namespace n on n.oid = c.relnamespace
      join pg_catalog.pg_attribute a on a.attrelid = c.oid and a.attname = 'tenant_id' and not a.attisdropped
      where n.nspname = 'public' and c.relkind = 'r'
      order by c.relname
    loop
      execute format('select count(*)::bigint from public.%I where tenant_id = $1', table_record.table_name)
        into current_count using target_tenant;
      return query select target_tenant, table_record.table_name, current_count;
    end loop;
  end loop;
end;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_ip_history(_tenant_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(tenant_id uuid, ip_address text, observed_at timestamp with time zone, source text, outcome text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_catalog'
AS $function$ begin if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if; return query select history.tenant_id, history.ip_address, history.observed_at, history.source, history.outcome from (select a.tenant_id, a.ip_address::text, a.created_at as observed_at, 'data_audit'::text as source, a.outcome from public.saas_data_audit_events a where a.ip_address is not null and (_tenant_id is null or a.tenant_id = _tenant_id) union all select l.tenant_id, l.ip_hint, l.created_at, 'login_attempt'::text, case when l.success then 'success' else 'failed' end from public.login_attempts l where nullif(trim(l.ip_hint), '') is not null and (_tenant_id is null or l.tenant_id = _tenant_id) union all select a.tenant_id, a.ip_hint, a.created_at, 'activity_log'::text, coalesce(a.status, 'observed') from public.activity_logs a where nullif(trim(a.ip_hint), '') is not null and (_tenant_id is null or a.tenant_id = _tenant_id)) history order by history.observed_at desc; end; $function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_overview()
 RETURNS TABLE(tenant_id uuid, tenant_name text, tenant_slug text, tenant_active boolean, tenant_status text, tenant_type text, parent_tenant_id uuid, branch_manager_name text, branch_manager_worker_id uuid, plan_code text, plan_name text, subscription_status text, isolation_mode text, deployment_status text, max_users integer, member_count bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  SELECT t.id, t.name, t.slug, t.active, t.status, 'company'::text, NULL::uuid, NULL::text, NULL::uuid,
    coalesce(p.code, CASE lower(s.plan) WHEN 'profesional' THEN 'pro' WHEN 'básico' THEN 'basico' ELSE lower(s.plan) END, 'basico'),
    coalesce(p.name, CASE lower(s.plan) WHEN 'profesional' THEN 'Profesional' WHEN 'básico' THEN 'Básico' ELSE s.plan END, 'Básico'),
    coalesce(s.status, 'trial'), 'strict'::text, coalesce(d.status, CASE WHEN t.active THEN 'active' ELSE 'stopped' END), ts.max_users,
    (SELECT count(*) FROM public.workers workers WHERE workers.tenant_id = t.id)
  FROM public.tenants t
  LEFT JOIN public.tenant_settings ts ON ts.tenant_id = t.id
  LEFT JOIN public.saas_tenant_subscriptions s ON s.tenant_id = t.id
  LEFT JOIN public.saas_plans p ON p.id = s.plan_id
  LEFT JOIN public.saas_tenant_deployments d ON d.tenant_id = t.id
  WHERE public.is_platform_owner() AND lower(t.name) <> 'dev team' AND t.active AND coalesce(lower(t.status), '') <> 'cortada'
  ORDER BY t.name;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_trash()
 RETURNS TABLE(tenant_id uuid, tenant_name text, tenant_slug text, tenant_active boolean, tenant_status text, member_count bigint, cut_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  SELECT t.id, t.name, t.slug, t.active, t.status, (SELECT count(*) FROM public.tenant_memberships m WHERE m.tenant_id = t.id), NULL::timestamptz
  FROM public.tenants t
  WHERE public.is_platform_owner() AND lower(t.name) <> 'dev team' AND (coalesce(lower(t.status), '') = 'cortada' OR NOT t.active)
  ORDER BY t.name;
$function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_view_settings()
 RETURNS TABLE(tenant_id uuid, default_view text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT ts.tenant_id, ts.default_view FROM public.tenant_settings ts WHERE public.is_platform_owner() ORDER BY ts.tenant_id; $function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_tenant_workers(_tenant_id uuid)
 RETURNS TABLE(id uuid, rut text, full_name text, email text, "position" text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$ begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if coalesce(public.current_user_role(), '') not in ('superadmin', 'developer') then raise exception 'PLATFORM_ROLE_REQUIRED'; end if; if not exists (select 1 from public.tenants t where t.id = _tenant_id and coalesce(t.active, false)) then raise exception 'TENANT_NOT_ACTIVE'; end if; return query select w.id, w.rut, w.full_name, w.email, w."position" from public.workers w where w.tenant_id = _tenant_id order by w.full_name limit 500; end; $function$;

CREATE OR REPLACE FUNCTION public.fetch_saas_worker_directory(_tenant_id uuid)
 RETURNS TABLE(id uuid, rut text, full_name text, email text, job_position text, active boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ BEGIN IF NOT (public.is_superadmin() OR public.is_platform_owner()) THEN RAISE EXCEPTION 'Solo el Dev Team puede revisar portales de trabajadores'; END IF; RETURN QUERY SELECT w.id, w.rut, w.full_name, w.email, w.position AS job_position, (coalesce(w.status, 'activo') NOT IN ('inactive','inactivo','terminated','terminado')) AS active FROM public.workers w WHERE w.tenant_id = _tenant_id ORDER BY w.full_name; END; $function$;

CREATE OR REPLACE FUNCTION public.fetch_tenant_role_templates(_tenant_id uuid)
 RETURNS SETOF tenant_role_permission_templates
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if not (public.is_platform_owner() or public.is_superadmin() or public.current_tenant_id() = _tenant_id) then raise exception 'TENANT_ROLE_TEMPLATES_NOT_ALLOWED'; end if; return query select * from public.tenant_role_permission_templates where tenant_id = _tenant_id order by role; end; $function$;

CREATE OR REPLACE FUNCTION public.generate_attendance_report(_rut text, _type text, _start date)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_end date; v_sum jsonb; v_id uuid; v_tenant uuid := current_tenant_id();
begin
  if not (is_admin() or current_user_role() in ('company_owner','human_resources')) then raise exception 'Not allowed' using errcode='42501'; end if;
  if _type not in ('semanal','mensual') then raise exception 'Bad period'; end if;
  v_end := case when _type = 'semanal' then _start + 6 else (date_trunc('month', _start) + interval '1 month - 1 day')::date end;
  v_sum := attendance_summary(v_tenant, _rut, _start, v_end);
  insert into attendance_reports (tenant_id, worker_rut, period_type, period_start, period_end, summary, row_hash, generated_by)
  values (v_tenant, _rut, _type, _start, v_end, v_sum,
    encode(extensions.digest(concat_ws('|', v_tenant, _rut, _type, _start, v_end, v_sum::text), 'sha256'), 'hex'), current_user_email())
  on conflict (tenant_id, worker_rut, period_type, period_start) do nothing
  returning id into v_id;
  return v_id;
end $function$;

CREATE OR REPLACE FUNCTION public.get_effective_tenant_access(_tenant_id uuid)
 RETURNS TABLE(tenant_id uuid, role text, permissions jsonb, plan_id uuid, plan_code text, plan_features jsonb, overrides jsonb, effective_modules jsonb, default_view text, max_users integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
declare current_email text := public.current_user_email(); membership public.tenant_memberships; account public.allowed_emails; settings public.tenant_settings; subscription public.saas_tenant_subscriptions; active_plan public.saas_plans; override_map jsonb := '{}'::jsonb; base_modules jsonb := '{}'::jsonb; permission_map jsonb := '{}'::jsonb;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not exists (select 1 from public.tenants t where t.id = _tenant_id and t.active) then raise exception 'TENANT_NOT_ACTIVE' using errcode = '42501'; end if;
  if not public.is_platform_owner() and not exists (select 1 from public.tenant_memberships m where m.tenant_id = _tenant_id and lower(m.user_email) = current_email and m.active) and not exists (select 1 from public.allowed_emails a where a.tenant_id = _tenant_id and lower(a.email) = current_email and a.active) then raise exception 'TENANT_ACCESS_DENIED' using errcode = '42501'; end if;
  select * into settings from public.tenant_settings where tenant_settings.tenant_id = _tenant_id;
  select * into subscription from public.saas_tenant_subscriptions where saas_tenant_subscriptions.tenant_id = _tenant_id;
  if subscription.plan_id is not null then select * into active_plan from public.saas_plans p where p.id = subscription.plan_id and p.active; end if;
  if active_plan.id is null and settings.plan is not null then select * into active_plan from public.saas_plans p where lower(p.code) = lower(settings.plan) and p.active order by p.sort_order limit 1; end if;
  select * into membership from public.tenant_memberships where tenant_memberships.tenant_id = _tenant_id and lower(tenant_memberships.user_email) = current_email and active limit 1;
  select * into account from public.allowed_emails where lower(allowed_emails.email) = current_email and active limit 1;
  permission_map := coalesce(account.permissions, '{}'::jsonb) || coalesce(membership.permissions, '{}'::jsonb);
  base_modules := coalesce(active_plan.feature_keys, settings.modules, '{}'::jsonb);
  select coalesce(jsonb_object_agg(o.feature_key, o.enabled), '{}'::jsonb) into override_map from public.saas_tenant_feature_overrides o where o.tenant_id = _tenant_id;
  return query select _tenant_id, case when public.is_platform_owner() then public.current_user_role() else coalesce(membership.role, account.role, 'guest') end, permission_map, active_plan.id, coalesce(active_plan.code, settings.plan, 'basico'), coalesce(active_plan.feature_keys, '{}'::jsonb), override_map, base_modules || override_map, coalesce(settings.default_view, active_plan.default_view, 'dashboard'), coalesce(settings.max_users, active_plan.max_users);
end;
$function$;

CREATE OR REPLACE FUNCTION public.gps_gate_enabled()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce((
    select settings.enabled
    from private.gps_gate_settings as settings
    where settings.id = 1
  ), false);
$function$;

CREATE OR REPLACE FUNCTION public.gps_session_is_verified()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select auth.uid() is not null
    and nullif(auth.jwt() ->> 'session_id', '') is not null
    and exists (
      select 1
      from private.gps_session_attestations as attestations
      where attestations.user_id = auth.uid()
        and attestations.session_id = (auth.jwt() ->> 'session_id')::uuid
    );
$function$;

CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT EXISTS (SELECT 1 FROM allowed_emails a WHERE lower(a.email)=current_user_email() AND a.active AND a.role IN ('developer','superadmin','admin','manager','prevencionista')) $function$;

CREATE OR REPLACE FUNCTION public.is_dt_inspector()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select exists (select 1 from allowed_emails a where lower(a.email) = current_user_email() and a.active
    and a.role = 'fiscalizador_dt' and (a.access_expires_at is null or a.access_expires_at > now()))
    and coalesce(auth.jwt() ->> 'aal', '') = 'aal2'
$function$;

CREATE OR REPLACE FUNCTION public.is_platform_identity(_email text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT EXISTS(SELECT 1 FROM allowed_emails WHERE lower(email)=lower(_email) AND active AND role IN ('developer','superadmin') AND tenant_id IS NULL) $function$;

CREATE OR REPLACE FUNCTION public.is_platform_owner()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select auth.uid() is not null
    and (
      public.current_user_email() = 'icsllstm@gmail.com'
      or exists (
        select 1
        from public.allowed_emails a
        where lower(a.email) = public.current_user_email()
          and a.active
          and a.role in ('developer', 'superadmin')
      )
      or exists (
        select 1
        from public.tenant_memberships m
        where lower(m.user_email) = public.current_user_email()
          and m.active
          and m.role in ('developer', 'superadmin')
      )
    );
$function$;

CREATE OR REPLACE FUNCTION public.is_superadmin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ SELECT EXISTS (SELECT 1 FROM allowed_emails a WHERE lower(a.email)=current_user_email() AND a.active AND a.role='superadmin') $function$;

CREATE OR REPLACE FUNCTION public.is_worker()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select coalesce(public.current_user_role() = 'worker', false)
    or exists (
      select 1
      from public.allowed_emails a
      join public.workers w
        on w.tenant_id = a.tenant_id
       and upper(regexp_replace(w.rut, '[.\s-]', '', 'g')) =
           upper(regexp_replace(a.worker_rut, '[.\s-]', '', 'g'))
      where lower(a.email) = public.current_user_email()
        and a.active = true
        and nullif(trim(a.worker_rut), '') is not null
    );
$function$;

CREATE OR REPLACE FUNCTION public.mfa_required_for_current_user()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
  select case
    when auth.uid() is null then false
    when coalesce(public.current_user_role(), 'unknown') = 'developer' then
      exists (
        select 1
        from public.allowed_emails ae
        where lower(ae.email) = public.current_user_email()
          and (
            coalesce((ae.permissions ->> 'mfa_required')::boolean, false)
            or (
              jsonb_typeof(ae.permissions -> 'mfa_required_tenant_ids') = 'array'
              and jsonb_array_length(ae.permissions -> 'mfa_required_tenant_ids') > 0
            )
          )
      )
    when coalesce(public.current_user_role(), 'unknown') = 'worker' then
      exists (
        select 1
        from public.allowed_emails ae
        where lower(ae.email) = public.current_user_email()
          and (
            coalesce((ae.permissions ->> 'mfa_required')::boolean, false)
            or (
              jsonb_typeof(ae.permissions -> 'mfa_required_tenant_ids') = 'array'
              and jsonb_array_length(ae.permissions -> 'mfa_required_tenant_ids') > 0
            )
            or exists (
              select 1
              from jsonb_each(
                case when jsonb_typeof(ae.permissions) = 'object'
                  then ae.permissions else '{}'::jsonb end
              ) as permission(key, value)
              where permission.key like 'can\_%' escape '\'
                and permission.value = 'true'::jsonb
            )
          )
      )
      or exists (
        select 1
        from public.tenant_memberships tm
        where lower(tm.user_email) = public.current_user_email()
          and tm.active = true
          and (
            lower(coalesce(tm.role, '')) in (
              'company_owner', 'admin', 'manager', 'human_resources',
              'prevencionista', 'operador', 'finance', 'accounting'
            )
            or exists (
              select 1
              from jsonb_each(
                case when jsonb_typeof(tm.permissions) = 'object'
                  then tm.permissions else '{}'::jsonb end
              ) as permission(key, value)
              where permission.key like 'can\_%' escape '\'
                and permission.value = 'true'::jsonb
            )
          )
      )
    else true
  end;
$function$;

CREATE OR REPLACE FUNCTION public.my_tenants()
 RETURNS TABLE(id uuid, name text, slug text, status text, is_active boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  SELECT t.id, t.name, t.slug, t.status, t.active
  FROM public.tenants t JOIN public.tenant_memberships m ON m.tenant_id = t.id
  WHERE lower(m.user_email) = public.current_user_email() AND m.active AND t.active AND coalesce(lower(t.status), '') <> 'cortada'
  UNION
  SELECT t.id, t.name, t.slug, t.status, t.active
  FROM public.tenants t
  WHERE public.is_platform_owner() AND t.active AND coalesce(lower(t.status), '') <> 'cortada';
$function$;

CREATE OR REPLACE FUNCTION public.protect_business_security_fields()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if auth.uid() is not null
     and not public.is_platform_owner()
     and lower(coalesce(old.email, '')) = public.current_user_email()
     and (
       new.role is distinct from old.role
       or new.permissions is distinct from old.permissions
       or new.tenant_id is distinct from old.tenant_id
       or new.active is distinct from old.active
     ) then
    raise exception 'PLATFORM_MEMBERSHIP_PROTECTED' using errcode = '42501';
  end if;
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.protect_saas_notification_content()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin if tg_op='UPDATE' and (new.tenant_id is distinct from old.tenant_id or new.template_key is distinct from old.template_key or new.channel is distinct from old.channel or new.message is distinct from old.message or new.created_at is distinct from old.created_at or new.title is distinct from old.title or new.priority is distinct from old.priority or new.created_by_email is distinct from old.created_by_email or new.metadata is distinct from old.metadata) then raise exception 'NOTIFICATION_CONTENT_IMMUTABLE' using errcode='42501'; end if; return new; end; $function$;

CREATE OR REPLACE FUNCTION public.provision_tenant_access(_tenant_id uuid, _email text, _role text, _permissions jsonb DEFAULT '{}'::jsonb)
 RETURNS allowed_emails
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$ declare result public.allowed_emails; actor_role text; clean_email text := lower(trim(_email)); requested_role text := lower(trim(_role)); requested_permissions jsonb := coalesce(_permissions, '{}'::jsonb); begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if _tenant_id is null then raise exception 'TENANT_REQUIRED'; end if; if clean_email = '' then raise exception 'EMAIL_REQUIRED'; end if; if requested_role not in ('company_owner','human_resources','admin','manager','prevencionista','operador') then raise exception 'ROLE_NOT_ALLOWED'; end if; if not exists (select 1 from public.tenants t where t.id = _tenant_id and coalesce(t.active,false)) then raise exception 'TENANT_NOT_ACTIVE'; end if; actor_role := coalesce(public.current_user_role(),'guest'); if actor_role in ('superadmin','developer') then null; elsif actor_role in ('company_owner','admin') then if requested_role not in ('human_resources','operador','prevencionista') then raise exception 'ROLE_ESCALATION_NOT_ALLOWED'; end if; if public.current_tenant_id() is distinct from _tenant_id then raise exception 'TENANT_CONTEXT_REQUIRED'; end if; else raise exception 'USER_MANAGEMENT_NOT_ALLOWED'; end if; if exists (select 1 from public.allowed_emails e where lower(e.email)=clean_email and e.tenant_id is not null and e.tenant_id <> _tenant_id) then raise exception 'EMAIL_ASSIGNED_TO_OTHER_TENANT'; end if; insert into public.allowed_emails(email,role,active,permissions,tenant_id) values(clean_email,requested_role,true,requested_permissions,_tenant_id) on conflict(email) do update set role=excluded.role,active=true,permissions=excluded.permissions,tenant_id=excluded.tenant_id returning * into result; insert into public.tenant_memberships(tenant_id,user_email,role,active,permissions) values(_tenant_id,clean_email,requested_role,true,requested_permissions) on conflict(user_email,tenant_id) do update set role=excluded.role,active=true,permissions=excluded.permissions; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.provision_worker_access(_tenant_id uuid, _email text, _worker_rut text, _permissions jsonb DEFAULT '{}'::jsonb)
 RETURNS allowed_emails
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$ declare result public.allowed_emails; actor_role text := coalesce(public.current_user_role(),'guest'); clean_email text := lower(trim(_email)); begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if _tenant_id is null or clean_email='' or trim(coalesce(_worker_rut,''))='' then raise exception 'WORKER_ACCESS_DATA_REQUIRED'; end if; if actor_role not in ('superadmin','developer','company_owner','human_resources','admin') then raise exception 'WORKER_MANAGEMENT_NOT_ALLOWED'; end if; if actor_role not in ('superadmin','developer') and public.current_tenant_id() is distinct from _tenant_id then raise exception 'TENANT_CONTEXT_REQUIRED'; end if; if not exists(select 1 from public.tenants t where t.id=_tenant_id and coalesce(t.active,false)) then raise exception 'TENANT_NOT_ACTIVE'; end if; if exists(select 1 from public.allowed_emails e where lower(e.email)=clean_email and e.tenant_id is not null and e.tenant_id <> _tenant_id) then raise exception 'EMAIL_ASSIGNED_TO_OTHER_TENANT'; end if; insert into public.allowed_emails(email,role,active,permissions,tenant_id,worker_rut,must_change_password,ad_synced) values(clean_email,'worker',true,coalesce(_permissions,'{}'::jsonb),_tenant_id,trim(_worker_rut),true,coalesce((_permissions->>'ad_synced')::boolean,false)) on conflict(email) do update set role='worker',active=true,permissions=excluded.permissions,tenant_id=excluded.tenant_id,worker_rut=excluded.worker_rut,must_change_password=true,ad_synced=excluded.ad_synced returning * into result; insert into public.tenant_memberships(tenant_id,user_email,role,active,permissions) values(_tenant_id,clean_email,'worker',true,coalesce(_permissions,'{}'::jsonb)) on conflict(user_email,tenant_id) do update set role='worker',active=true,permissions=excluded.permissions; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.publish_saas_notification(_tenant_id uuid, _template_key text, _title text, _message text, _priority text DEFAULT 'normal'::text, _metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS saas_customer_notifications
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare result public.saas_customer_notifications; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode='42501'; end if; if not exists(select 1 from public.tenants where id=_tenant_id and active) then raise exception 'TENANT_NOT_ACTIVE' using errcode='22023'; end if; insert into public.saas_customer_notifications(tenant_id,template_key,channel,title,message,priority,created_by_email,metadata) values(_tenant_id,trim(_template_key),'in_app',trim(_title),trim(_message),coalesce(_priority,'normal'),public.current_user_email(),coalesce(_metadata,'{}'::jsonb)) returning * into result; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.record_saas_data_audit(_tenant_id uuid, _action text, _resource_type text, _resource_id uuid DEFAULT NULL::uuid, _classification text DEFAULT NULL::text, _outcome text DEFAULT 'success'::text, _metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ declare result_id uuid; begin if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if; insert into public.saas_data_audit_events(tenant_id, actor_user_id, action, resource_type, resource_id, classification, outcome, metadata) values (_tenant_id, auth.uid(), left(_action, 120), left(_resource_type, 80), _resource_id, left(_classification, 40), _outcome, coalesce(_metadata, '{}'::jsonb) - 'password' - 'token' - 'secret' - 'credential') returning id into result_id; return result_id; end $function$;

CREATE OR REPLACE FUNCTION public.refresh_tenant_usage_daily(_tenant_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(tenant_id uuid, usage_date date, records_count bigint, storage_bytes bigint, files_count bigint, plan_storage_limit_bytes bigint, usage_breakdown jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ declare tr record; m record; b jsonb; lim bigint; begin if auth.uid() is null or not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode='42501'; end if; for tr in select t.id from public.tenants t where t.active and (_tenant_id is null or t.id=_tenant_id) loop select * into m from public.calculate_tenant_usage(tr.id); b := public.calculate_tenant_usage_breakdown(tr.id); select p.storage_limit_bytes into lim from public.saas_tenant_subscriptions s join public.saas_plans p on p.id=s.plan_id where s.tenant_id=tr.id limit 1; insert into public.saas_tenant_usage_daily(tenant_id,usage_date,records_count,storage_bytes,files_count,plan_storage_limit_bytes,usage_breakdown,calculated_at) values(tr.id,current_date,m.records_count,m.storage_bytes,m.files_count,lim,b,now()) on conflict on constraint saas_tenant_usage_daily_tenant_id_usage_date_key do update set records_count=excluded.records_count,storage_bytes=excluded.storage_bytes,files_count=excluded.files_count,plan_storage_limit_bytes=excluded.plan_storage_limit_bytes,usage_breakdown=excluded.usage_breakdown,calculated_at=excluded.calculated_at; end loop; return query select u.tenant_id,u.usage_date,u.records_count,u.storage_bytes,u.files_count,u.plan_storage_limit_bytes,u.usage_breakdown from public.saas_tenant_usage_daily u where u.usage_date=current_date and (_tenant_id is null or u.tenant_id=_tenant_id) order by u.tenant_id; end; $function$;

CREATE OR REPLACE FUNCTION public.replace_tenant_role_templates(_tenant_id uuid, _templates jsonb)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ declare item jsonb; count_inserted integer := 0; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if not (public.is_platform_owner() or public.is_superadmin()) then raise exception 'PLATFORM_ROLE_REQUIRED'; end if; if not exists (select 1 from public.tenants where id = _tenant_id and coalesce(active,false)) then raise exception 'TENANT_NOT_ACTIVE'; end if; delete from public.tenant_role_permission_templates where tenant_id = _tenant_id; for item in select * from jsonb_array_elements(coalesce(_templates,'[]'::jsonb)) loop if (item->>'role') in ('company_owner','human_resources','admin','manager','prevencionista','operador','worker') then insert into public.tenant_role_permission_templates(tenant_id,role,permissions) values(_tenant_id,item->>'role',coalesce(item->'permissions','{}'::jsonb)); count_inserted := count_inserted + 1; end if; end loop; return count_inserted; end; $function$;

CREATE OR REPLACE FUNCTION public.respond_attendance_rectification(_id uuid, _accept boolean, _comment text DEFAULT NULL::text, _ip text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  r public.attendance_rectifications;
  v_tenant_id uuid;
  v_worker_rut text;
  v_comment text;
  v_response_at timestamptz;
BEGIN
  IF auth.uid() IS NULL OR _accept IS NULL THEN
    RAISE EXCEPTION 'An authenticated worker response is required'
      USING ERRCODE = '42501';
  END IF;

  v_tenant_id := public.current_tenant_id();
  v_worker_rut := NULLIF(
    pg_catalog.regexp_replace(
      pg_catalog.upper(pg_catalog.btrim(COALESCE(public.current_worker_rut(), ''))),
      '[.[:space:]-]',
      '',
      'g'
    ),
    ''
  );

  IF v_tenant_id IS NULL OR v_worker_rut IS NULL THEN
    RAISE EXCEPTION 'Not allowed' USING ERRCODE = '42501';
  END IF;

  SELECT rectification.*
    INTO r
    FROM public.attendance_rectifications AS rectification
    WHERE rectification.id = _id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Not allowed' USING ERRCODE = '42501';
  END IF;

  IF r.tenant_id IS DISTINCT FROM v_tenant_id
    OR NULLIF(
      pg_catalog.regexp_replace(pg_catalog.upper(pg_catalog.btrim(r.worker_rut)), '[.[:space:]-]', '', 'g'),
      ''
    ) IS DISTINCT FROM v_worker_rut THEN
    RAISE EXCEPTION 'Not allowed' USING ERRCODE = '42501';
  END IF;

  IF r.status IS DISTINCT FROM 'pendiente' THEN
    RAISE EXCEPTION 'Already answered' USING ERRCODE = '55000';
  END IF;

  v_comment := pg_catalog.left(_comment, 1000);
  v_response_at := pg_catalog.clock_timestamp();
  PERFORM pg_catalog.set_config('bjsig.rect_response', 'on', true);

  UPDATE public.attendance_rectifications
    SET status = CASE WHEN _accept THEN 'aceptada' ELSE 'rechazada' END,
        worker_response_at = v_response_at,
        worker_comment = v_comment,
        worker_ip = NULL,
        response_hash = pg_catalog.encode(
          extensions.digest(
            pg_catalog.concat_ws('|', r.row_hash, _accept, v_response_at, v_comment),
            'sha256'
          ),
          'hex'
        )
    WHERE id = _id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.respond_attendance_report(_id uuid, _conforme boolean, _comment text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare r attendance_reports;
begin
  select * into r from attendance_reports where id = _id for update;
  if r.id is null or r.tenant_id <> current_tenant_id()
     or regexp_replace(upper(r.worker_rut),'[.[:space:]-]','','g') <> regexp_replace(upper(coalesce(current_worker_rut(),'')),'[.[:space:]-]','','g') then
    raise exception 'Not allowed' using errcode='42501'; end if;
  if r.worker_status <> 'pendiente' then raise exception 'Already answered' using errcode='55000'; end if;
  update attendance_reports set worker_status = case when _conforme then 'conforme' else 'observado' end,
    worker_response_at = now(), worker_comment = left(_comment, 1000),
    response_hash = encode(extensions.digest(concat_ws('|', r.row_hash, _conforme, now(), _comment), 'sha256'), 'hex')
  where id = _id;
end $function$;

CREATE OR REPLACE FUNCTION public.restore_saas_tenant(_tenant_id uuid, _reason text DEFAULT NULL::text)
 RETURNS TABLE(tenant_id uuid, tenant_name text, tenant_active boolean, tenant_status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
DECLARE tenant_row public.tenants%rowtype; clean_reason text := nullif(trim(coalesce(_reason, '')), '');
BEGIN
  IF auth.uid() IS NULL OR NOT public.is_platform_owner() THEN RAISE EXCEPTION 'PLATFORM_ROLE_REQUIRED' USING errcode = '42501'; END IF;
  SELECT t.* INTO tenant_row FROM public.tenants t WHERE t.id = _tenant_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'TENANT_NOT_FOUND' USING errcode = '22023'; END IF;
  IF lower(tenant_row.name) = 'dev team' THEN RAISE EXCEPTION 'PLATFORM_TENANT_NOT_MUTABLE' USING errcode = '42501'; END IF;
  IF coalesce(lower(tenant_row.status), '') <> 'cortada' AND tenant_row.active THEN RAISE EXCEPTION 'TENANT_NOT_IN_TRASH' USING errcode = '22023'; END IF;
  UPDATE public.tenants SET active = true, status = 'activa' WHERE id = _tenant_id;
  UPDATE public.tenant_memberships SET active = true WHERE tenant_id = _tenant_id;
  UPDATE public.allowed_emails SET active = true WHERE tenant_id = _tenant_id;
  INSERT INTO public.saas_tenant_deployments(tenant_id, status, reason, updated_at) VALUES (_tenant_id, 'active', clean_reason, now())
  ON CONFLICT (tenant_id) DO UPDATE SET status = 'active', reason = excluded.reason, updated_at = excluded.updated_at;
  UPDATE public.saas_tenant_subscriptions SET status = 'active', updated_at = now() WHERE tenant_id = _tenant_id;
  INSERT INTO public.activity_logs(tenant_id, name, label, action, entity, entity_id, entity_label, details, user_email, user_role)
  VALUES (_tenant_id, 'saas.tenant.restore', 'Empresa restaurada desde papelera', 'saas.tenant.restore', 'tenant', _tenant_id, tenant_row.name, jsonb_build_object('reason', clean_reason), public.current_user_email(), public.current_user_role());
  RETURN QUERY SELECT t.id, t.name, t.active, t.status FROM public.tenants t WHERE t.id = _tenant_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.set_active_tenant(_tenant_id uuid, _reason text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode = '42501'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.tenants t WHERE t.id = _tenant_id AND t.active AND coalesce(lower(t.status), '') <> 'cortada') THEN
    RAISE EXCEPTION 'TENANT_NOT_ACTIVE' USING errcode = '42501';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.tenant_memberships m WHERE m.tenant_id = _tenant_id AND lower(m.user_email) = public.current_user_email() AND m.active) AND NOT public.is_platform_owner() THEN
    RAISE EXCEPTION 'TENANT_ACCESS_DENIED' USING errcode = '42501';
  END IF;
  INSERT INTO public.user_tenant_context(user_email, tenant_id) VALUES (public.current_user_email(), _tenant_id)
  ON CONFLICT (user_email) DO UPDATE SET tenant_id = excluded.tenant_id, updated_at = now();
END;
$function$;

CREATE OR REPLACE FUNCTION public.set_saas_tenant_feature_override(_tenant_id uuid, _feature_key text, _enabled boolean, _reason text DEFAULT NULL::text)
 RETURNS saas_tenant_feature_overrides
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$ declare result public.saas_tenant_feature_overrides; begin if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if; if coalesce(public.current_user_role(), '') not in ('superadmin', 'developer') then raise exception 'PLATFORM_ROLE_REQUIRED'; end if; if not exists (select 1 from public.tenants t where t.id = _tenant_id and coalesce(t.active, false)) then raise exception 'TENANT_NOT_ACTIVE'; end if; if _feature_key is null or length(trim(_feature_key)) = 0 then raise exception 'FEATURE_KEY_REQUIRED'; end if; insert into public.saas_tenant_feature_overrides (tenant_id, feature_key, enabled, reason, updated_at) values (_tenant_id, trim(_feature_key), _enabled, _reason, now()) on conflict (tenant_id, feature_key) do update set enabled = excluded.enabled, reason = excluded.reason, updated_at = now() returning * into result; return result; end; $function$;

CREATE OR REPLACE FUNCTION public.set_saas_tenant_landing_enabled(_tenant_id uuid, _enabled boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
declare
  tenant_name text;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if;
  if _tenant_id is null or _enabled is null then raise exception 'INVALID_LANDING_STATUS' using errcode = '22023'; end if;

  select t.name into tenant_name
  from public.tenants as t
  where t.id = _tenant_id
  for update;
  if not found then raise exception 'TENANT_NOT_FOUND' using errcode = '22023'; end if;
  if lower(tenant_name) = 'dev team' then raise exception 'PLATFORM_TENANT_NOT_MUTABLE' using errcode = '42501'; end if;

  insert into public.tenant_branding(tenant_id, landing_enabled, updated_at)
  values (_tenant_id, _enabled, now())
  on conflict (tenant_id) do update set landing_enabled = excluded.landing_enabled, updated_at = now();

  insert into public.activity_logs(
    tenant_id, name, label, action, entity, entity_id, entity_label, details, user_email, user_role
  ) values (
    _tenant_id,
    'saas.tenant.landing',
    'Publicación de landing empresarial actualizada',
    'saas.tenant.landing',
    'tenant_landing',
    _tenant_id,
    tenant_name,
    jsonb_build_object('enabled', _enabled),
    public.current_user_email(),
    public.current_user_role()
  );
end;
$function$;

CREATE OR REPLACE FUNCTION public.set_saas_tenant_lifecycle(_tenant_id uuid, _status text, _reason text DEFAULT NULL::text)
 RETURNS TABLE(tenant_id uuid, tenant_name text, tenant_active boolean, tenant_status text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  clean_status text := lower(trim(coalesce(_status, '')));
  clean_reason text := nullif(trim(coalesce(_reason, '')), '');
  tenant_row public.tenants%rowtype;
  next_active boolean;
  deployment_status text;
  subscription_status text;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if;
  if clean_status not in ('activa', 'suspendida', 'cortada') then raise exception 'INVALID_TENANT_STATUS' using errcode = '22023'; end if;
  select t.* into tenant_row from public.tenants as t where t.id = _tenant_id for update;
  if not found then raise exception 'TENANT_NOT_FOUND' using errcode = '22023'; end if;
  if lower(tenant_row.name) = 'dev team' then raise exception 'PLATFORM_TENANT_NOT_MUTABLE' using errcode = '42501'; end if;
  next_active := clean_status = 'activa';
  deployment_status := case when next_active then 'active' else 'stopped' end;
  subscription_status := case clean_status when 'activa' then 'active' when 'suspendida' then 'suspended' else 'cancelled' end;
  update public.tenants as t set active = next_active, status = clean_status where t.id = _tenant_id;
  update public.tenant_memberships as tm set active = next_active where tm.tenant_id = _tenant_id;
  update public.allowed_emails as ae set active = next_active where ae.tenant_id = _tenant_id;
  update public.saas_tenant_deployments as dep set status = deployment_status, reason = clean_reason, updated_at = now() where dep.tenant_id = _tenant_id;
  if not found then insert into public.saas_tenant_deployments(tenant_id, status, reason, updated_at) values (_tenant_id, deployment_status, clean_reason, now()); end if;
  update public.saas_tenant_subscriptions as stsub set status = subscription_status, updated_at = now() where stsub.tenant_id = _tenant_id;
  insert into public.activity_logs(tenant_id, name, label, action, entity, entity_id, entity_label, details, user_email, user_role) values (_tenant_id, 'saas.tenant.lifecycle', 'Estado comercial de empresa actualizado', 'saas.tenant.lifecycle', 'tenant', _tenant_id, tenant_row.name, jsonb_build_object('status', clean_status, 'active', next_active, 'reason', clean_reason), public.current_user_email(), public.current_user_role());
  return query select t.id, t.name, t.active, t.status from public.tenants as t where t.id = _tenant_id;
end;
$function$;

CREATE OR REPLACE FUNCTION public.shift_actor_can_write()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
  select public.is_platform_owner()
    or coalesce(public.current_user_role(), 'guest') in (
      'superadmin', 'developer', 'company_owner', 'admin',
      'human_resources', 'prevencionista', 'manager'
    )
    or exists (
      select 1
      from public.tenant_memberships tm
      where lower(tm.user_email) = public.current_user_email()
        and tm.active = true
        and tm.tenant_id = public.current_tenant_id()
        and lower(coalesce(tm.role, '')) in (
          'superadmin', 'developer', 'company_owner', 'admin',
          'human_resources', 'prevencionista', 'manager'
        )
    );
$function$;

CREATE OR REPLACE FUNCTION public.touch_saas_billing_notice_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin new.updated_at = now(); return new; end; $function$;

CREATE OR REPLACE FUNCTION public.touch_saas_governance_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin new.updated_at = now(); return new; end $function$;

CREATE OR REPLACE FUNCTION public.touch_saas_ip_access_rule_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin new.updated_at = now(); return new; end $function$;

CREATE OR REPLACE FUNCTION public.touch_saas_onboarding_profile_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin new.updated_at = now(); return new; end; $function$;

CREATE OR REPLACE FUNCTION public.touch_saas_tenant_contract_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ begin new.updated_at = now(); return new; end; $function$;

CREATE OR REPLACE FUNCTION public.trg_set_tenant_id()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$ DECLARE v_worker_tenant uuid; BEGIN IF TG_TABLE_NAME = 'allowed_emails' AND NEW.worker_rut IS NOT NULL THEN SELECT w.tenant_id INTO v_worker_tenant FROM public.workers w WHERE w.rut = NEW.worker_rut LIMIT 1; IF v_worker_tenant IS NOT NULL THEN NEW.tenant_id := v_worker_tenant; RETURN NEW; END IF; END IF; IF NEW.tenant_id IS NULL THEN NEW.tenant_id := public.current_tenant_id(); END IF; IF NEW.tenant_id IS NULL THEN IF TG_TABLE_NAME = 'allowed_emails' AND NEW.role IN ('superadmin', 'developer') THEN RETURN NEW; END IF; RAISE EXCEPTION 'Tenant no resoluble: la operación debe ejecutarse dentro de una empresa autorizada'; END IF; RETURN NEW; END; $function$;

CREATE OR REPLACE FUNCTION public.update_public_landing_settings(_visual_assets jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
declare
  field record;
  asset_url text;
begin
  if auth.uid() is null then
    raise exception 'AUTH_REQUIRED' using errcode = '42501';
  end if;
  if not public.is_platform_owner() then
    raise exception 'Only an authorized platform developer may update the main landing'
      using errcode = '42501';
  end if;
  if _visual_assets is null
     or jsonb_typeof(_visual_assets) <> 'object'
     or octet_length(_visual_assets::text) > 16384 then
    raise exception 'Invalid public landing settings';
  end if;

  if exists (
    select 1
    from jsonb_object_keys(_visual_assets) as keys(key)
    where key not in (
      'favicon_url', 'header_image_url', 'hero_image_url', 'hero_link_url', 'hero_opacity', 'icon_urls', 'landing'
    )
  ) then
    raise exception 'Unsupported public landing setting';
  end if;

  for field in
    select key, value
    from jsonb_each(_visual_assets)
    where key in ('favicon_url', 'header_image_url', 'hero_image_url')
  loop
    if jsonb_typeof(field.value) <> 'string' then
      raise exception 'Image settings must be strings';
    end if;
    asset_url := field.value #>> '{}';
    if asset_url <> '' and (
      char_length(asset_url) > 2048
      or asset_url !~* '^https://[^[:space:]"<>]+$'
    ) then
      raise exception 'Image URLs must be valid HTTPS URLs';
    end if;
  end loop;

  if _visual_assets ? 'hero_link_url' then
    if jsonb_typeof(_visual_assets -> 'hero_link_url') <> 'string' then
      raise exception 'Hero link must be a string';
    end if;
    asset_url := _visual_assets ->> 'hero_link_url';
    if asset_url <> '' and (
      char_length(asset_url) > 2048
      or not (
        asset_url = '/'
        or asset_url ~ '^/[^/[:space:]"<>]'
        or asset_url ~ '^#[[:alnum:]_-]+$'
        or asset_url ~* '^https://[^[:space:]"<>]+$'
      )
    ) then
      raise exception 'Hero link must be HTTPS or a same-site path';
    end if;
  end if;

  if _visual_assets ? 'hero_opacity' then
    if jsonb_typeof(_visual_assets -> 'hero_opacity') <> 'number' then
      raise exception 'Hero opacity must be a number';
    end if;
    if (_visual_assets ->> 'hero_opacity')::numeric < 0
       or (_visual_assets ->> 'hero_opacity')::numeric > 1 then
      raise exception 'Hero opacity must be between 0 and 1';
    end if;
  end if;

  if _visual_assets ? 'landing' then
    if jsonb_typeof(_visual_assets -> 'landing') <> 'object' then
      raise exception 'Landing content must be an object';
    end if;
    if exists (
      select 1
      from jsonb_object_keys(_visual_assets -> 'landing') as keys(key)
      where key not in ('hero_title', 'hero_description', 'cta_label')
    ) then
      raise exception 'Unsupported landing content field';
    end if;
    for field in select key, value from jsonb_each(_visual_assets -> 'landing') loop
      if jsonb_typeof(field.value) <> 'string' then
        raise exception 'Landing copy must be text';
      end if;
      if (field.key = 'hero_title' and char_length(field.value #>> '{}') > 160)
         or (field.key = 'hero_description' and char_length(field.value #>> '{}') > 400)
         or (field.key = 'cta_label' and char_length(field.value #>> '{}') > 100) then
        raise exception 'Landing copy exceeds its allowed length';
      end if;
    end loop;
  end if;

  if _visual_assets ? 'icon_urls' then
    if jsonb_typeof(_visual_assets -> 'icon_urls') <> 'object' then
      raise exception 'Icon URLs must be an object';
    end if;
    if exists (
      select 1
      from jsonb_object_keys(_visual_assets -> 'icon_urls') as keys(key)
      where key not in ('brand', 'hero', 'feature', 'cta')
    ) then
      raise exception 'Unsupported landing icon';
    end if;
    for field in select key, value from jsonb_each(_visual_assets -> 'icon_urls') loop
      if jsonb_typeof(field.value) <> 'string' then
        raise exception 'Icon URLs must be strings';
      end if;
      asset_url := field.value #>> '{}';
      if asset_url <> '' and (
        char_length(asset_url) > 2048
        or asset_url !~* '^https://[^[:space:]"<>]+$'
      ) then
        raise exception 'Icon URLs must be valid HTTPS URLs';
      end if;
    end loop;
  end if;

  insert into public.public_landing_settings (id, visual_assets, updated_at)
  values (1, _visual_assets, now())
  on conflict (id) do update
    set visual_assets = excluded.visual_assets,
        updated_at = excluded.updated_at;
end;
$function$;

CREATE OR REPLACE FUNCTION public.update_saas_public_landing(_enabled boolean, _hero_title text, _hero_description text, _primary_cta_label text, _whatsapp_phone text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
declare
  clean_phone text := regexp_replace(trim(coalesce(_whatsapp_phone, '')), '[^0-9]', '', 'g');
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not public.is_platform_owner() then raise exception 'PLATFORM_ROLE_REQUIRED' using errcode = '42501'; end if;
  if _enabled is null then raise exception 'INVALID_LANDING_STATUS' using errcode = '22023'; end if;
  if char_length(trim(coalesce(_hero_title, ''))) not between 1 and 180 then
    raise exception 'INVALID_LANDING_TITLE' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(_hero_description, ''))) not between 1 and 600 then
    raise exception 'INVALID_LANDING_DESCRIPTION' using errcode = '22023';
  end if;
  if char_length(trim(coalesce(_primary_cta_label, ''))) not between 1 and 100 then
    raise exception 'INVALID_LANDING_CTA' using errcode = '22023';
  end if;
  if char_length(clean_phone) not between 8 and 15 then
    raise exception 'INVALID_LANDING_WHATSAPP' using errcode = '22023';
  end if;

  insert into public.saas_public_landing_settings as current_settings(
    singleton, enabled, hero_title, hero_description, primary_cta_label, whatsapp_phone, updated_at, updated_by
  ) values (
    true, _enabled, trim(_hero_title), trim(_hero_description), trim(_primary_cta_label), clean_phone, now(), auth.uid()
  )
  on conflict (singleton) do update set
    enabled = excluded.enabled,
    hero_title = excluded.hero_title,
    hero_description = excluded.hero_description,
    primary_cta_label = excluded.primary_cta_label,
    whatsapp_phone = excluded.whatsapp_phone,
    updated_at = now(),
    updated_by = auth.uid();

  insert into public.activity_logs(
    name, label, action, entity, entity_label, details, user_email, user_role
  ) values (
    'saas.public_landing.update',
    'Configuración de landing SaaS actualizada',
    'saas.public_landing.update',
    'saas_public_landing',
    case when _enabled then 'Landing publicada' else 'Landing desactivada' end,
    jsonb_build_object('enabled', _enabled),
    public.current_user_email(),
    public.current_user_role()
  );
end;
$function$;

CREATE OR REPLACE FUNCTION public.update_saas_tenant_branding(_tenant_id uuid, _company_name text, _logo_url text, _color_theme text, _glass_opacity text, _landing_enabled boolean DEFAULT true, _landing_cta_label text DEFAULT 'Solicitar una demo'::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if not public.is_platform_owner() then raise exception 'Only the platform owner or an authorized Dev Team operator may update branding'; end if; if _tenant_id is null or not exists(select 1 from public.tenants where id=_tenant_id) then raise exception 'Tenant not found'; end if; insert into public.tenant_branding(tenant_id,company_name,logo_url,color_theme,glass_opacity,landing_enabled,landing_cta_label,updated_at) values(_tenant_id,left(trim(coalesce(_company_name,'')),200),left(trim(coalesce(_logo_url,'')),1000),left(trim(coalesce(_color_theme,'blue')),500),left(trim(coalesce(_glass_opacity,'0.8')),20),coalesce(_landing_enabled,true),left(trim(coalesce(_landing_cta_label,'Solicitar una demo')),100),now()) on conflict(tenant_id) do update set company_name=excluded.company_name,logo_url=excluded.logo_url,color_theme=excluded.color_theme,glass_opacity=excluded.glass_opacity,landing_enabled=excluded.landing_enabled,landing_cta_label=excluded.landing_cta_label,updated_at=now(); end; $function$;

CREATE OR REPLACE FUNCTION public.update_saas_tenant_branding(_tenant_id uuid, _company_name text, _logo_url text, _color_theme text, _glass_opacity text, _landing_enabled boolean, _landing_cta_label text, _visual_assets jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if;
  if not public.is_platform_owner() then raise exception 'Only the platform owner or an authorized Dev Team operator may update branding'; end if;
  if _tenant_id is null or not exists(select 1 from public.tenants where id=_tenant_id) then raise exception 'Tenant not found'; end if;
  if jsonb_typeof(coalesce(_visual_assets, '{}'::jsonb)) <> 'object' then raise exception 'visual_assets must be a JSON object'; end if;
  insert into public.tenant_branding(tenant_id,company_name,logo_url,color_theme,glass_opacity,landing_enabled,landing_cta_label,visual_assets,updated_at)
  values(_tenant_id,left(trim(coalesce(_company_name,'')),200),left(trim(coalesce(_logo_url,'')),1000),left(trim(coalesce(_color_theme,'blue')),500),left(trim(coalesce(_glass_opacity,'0.8')),20),coalesce(_landing_enabled,true),left(trim(coalesce(_landing_cta_label,'Solicitar una demo')),100),coalesce(_visual_assets,'{}'::jsonb),now())
  on conflict(tenant_id) do update set company_name=excluded.company_name,logo_url=excluded.logo_url,color_theme=excluded.color_theme,glass_opacity=excluded.glass_opacity,landing_enabled=excluded.landing_enabled,landing_cta_label=excluded.landing_cta_label,visual_assets=excluded.visual_assets,updated_at=now();
end;
$function$;

CREATE OR REPLACE FUNCTION public.update_saas_tenant_default_view(_tenant_id uuid, _default_view text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$ begin if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='42501'; end if; if not public.is_platform_owner() then raise exception 'Only the platform owner or an authorized Dev Team operator may update default views'; end if; if _default_view not in ('dashboard','calendar','workers','terrain','incidents','docs','trainings','shifts','indicators','iso','payroll','performance','vacations','finiquitos','securitytalks','ipermatrix','compliancedocs','departments','organigrama','eppwarehouse','treasury','commercial','medicallicenses','communications','extendedfinance','gdpr','harassmentreports','securitybreaches') then raise exception 'Invalid default view'; end if; if not exists(select 1 from public.tenants where id=_tenant_id) then raise exception 'Tenant not found'; end if; insert into public.tenant_settings(tenant_id,default_view,updated_at) values(_tenant_id,_default_view,now()) on conflict(tenant_id) do update set default_view=excluded.default_view,updated_at=now(); end; $function$;

CREATE OR REPLACE FUNCTION public.upsert_platform_operator(_email text, _permissions jsonb, _tenant_ids uuid[] DEFAULT '{}'::uuid[], _active boolean DEFAULT true)
 RETURNS TABLE(email text, active boolean, permissions jsonb, tenant_ids uuid[])
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
DECLARE
  clean_email text := lower(trim(_email));
  requested_permissions jsonb := coalesce(_permissions, '{}'::jsonb);
  operator_id uuid;
  selected_tenant uuid;
  result_ids uuid[];
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode='42501'; END IF;
  IF NOT public.is_platform_owner() THEN RAISE EXCEPTION 'PLATFORM_ROLE_REQUIRED' USING errcode='42501'; END IF;
  IF clean_email = '' THEN RAISE EXCEPTION 'EMAIL_REQUIRED' USING errcode='22023'; END IF;
  IF EXISTS (SELECT 1 FROM unnest(coalesce(_tenant_ids, '{}'::uuid[])) AS requested(id) LEFT JOIN public.tenants AS tenants_row ON tenants_row.id=requested.id WHERE tenants_row.id IS NULL OR NOT tenants_row.active) THEN RAISE EXCEPTION 'TENANT_NOT_ACTIVE' USING errcode='22023'; END IF;
  INSERT INTO public.allowed_emails AS allowed(email, role, active, permissions, tenant_id)
    VALUES (clean_email, 'developer', _active, requested_permissions, NULL)
    ON CONFLICT ON CONSTRAINT allowed_emails_email_key DO UPDATE
      SET role='developer', active=EXCLUDED.active, permissions=EXCLUDED.permissions, tenant_id=NULL
    RETURNING allowed.id INTO operator_id;
  DELETE FROM public.tenant_memberships AS memberships WHERE lower(memberships.user_email)=clean_email AND memberships.role='developer';
  FOREACH selected_tenant IN ARRAY coalesce(_tenant_ids, '{}'::uuid[]) LOOP
    INSERT INTO public.tenant_memberships AS memberships(tenant_id,user_email,role,active,permissions)
      VALUES(selected_tenant, clean_email, 'developer', _active, requested_permissions)
      ON CONFLICT(user_email,tenant_id) DO UPDATE
        SET role='developer', active=EXCLUDED.active, permissions=EXCLUDED.permissions;
  END LOOP;
  SELECT coalesce(array_agg(memberships.tenant_id ORDER BY memberships.tenant_id), '{}'::uuid[])
    INTO result_ids FROM public.tenant_memberships AS memberships
    WHERE lower(memberships.user_email)=clean_email AND memberships.role='developer' AND memberships.active;
  IF coalesce(array_length(coalesce(_tenant_ids, '{}'::uuid[]),1),0) > 0 THEN
    FOREACH selected_tenant IN ARRAY _tenant_ids LOOP
      INSERT INTO public.activity_logs(tenant_id, name, label, action, entity, entity_id, entity_label, details, user_email, user_role)
      VALUES(selected_tenant, 'platform.membership.upsert', 'Equipo Dev actualizado', 'platform.membership.upsert', 'platform_operator', operator_id, clean_email, jsonb_build_object('active',_active,'tenant_ids',_tenant_ids,'permissions',requested_permissions), public.current_user_email(), public.current_user_role());
    END LOOP;
  END IF;
  RETURN QUERY SELECT clean_email, _active, requested_permissions, result_ids;
END;
$function$;

CREATE OR REPLACE FUNCTION public.verify_attendance_chain()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_tenant uuid := public.current_tenant_id();
  r record;
  v_prev text := 'GENESIS';
  v_bad integer := 0;
  v_total integer := 0;
  v_first uuid;
BEGIN
  IF NOT (public.is_admin() OR public.is_dt_inspector()
      OR public.current_user_role() IN ('company_owner', 'human_resources')) THEN
    RAISE EXCEPTION 'Not allowed' USING errcode = '42501';
  END IF;

  FOR r IN
    SELECT * FROM public.qr_scan_events
     WHERE tenant_id = v_tenant AND row_hash IS NOT NULL
     ORDER BY chain_sequence NULLS FIRST, server_received_at, id
  LOOP
    v_total := v_total + 1;
    IF r.prev_hash IS DISTINCT FROM v_prev
       OR r.row_hash IS DISTINCT FROM encode(extensions.digest(concat_ws('|', r.prev_hash,
         r.id, r.tenant_id, r.worker_rut, r.scan_type,
         to_char(r.server_received_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US'),
         r.latitude, r.longitude, r.receipt_code), 'sha256'), 'hex') THEN
      v_bad := v_bad + 1;
      v_first := coalesce(v_first, r.id);
    END IF;
    v_prev := r.row_hash;
  END LOOP;
  RETURN jsonb_build_object('total', v_total, 'alteradas', v_bad,
    'primera_alterada', v_first, 'integra', v_bad = 0);
END;
$function$;

CREATE OR REPLACE FUNCTION public.verify_attendance_receipt(_code text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select jsonb_build_object('valido', true, 'tipo', q.scan_type, 'fecha', q.scan_date, 'hora', q.scan_time,
    'hora_utc', q.server_received_at, 'fuente_hora', q.time_source, 'desfase_ms', q.official_offset_ms,
    'empresa', t.name, 'rut', '****' || right(regexp_replace(q.worker_rut,'[.[:space:]-]','','g'), 4), 'huella', q.row_hash)
  from qr_scan_events q left join tenants t on t.id = q.tenant_id
  where q.receipt_code = upper(left(_code, 32)) limit 1
$function$;

CREATE OR REPLACE FUNCTION public.verify_saas_log_isolation()
 RETURNS TABLE(check_name text, passed boolean, detail text)
 LANGUAGE sql
 STABLE
 SET search_path TO 'public', 'pg_temp'
AS $function$ select 'activity_logs_tenant_column'::text, exists(select 1 from information_schema.columns where table_schema='public' and table_name='activity_logs' and column_name='tenant_id'), 'Cada actividad debe tener tenant_id'::text union all select 'activity_logs_rls_enabled'::text, coalesce((select relrowsecurity from pg_class where oid='public.activity_logs'::regclass), false), 'RLS debe estar habilitado'::text union all select 'tenant_boundary_policy'::text, exists(select 1 from pg_policies where schemaname='public' and tablename='activity_logs' and policyname='tenant_boundary_activity_logs'), 'La política tenant_boundary_activity_logs debe existir'::text union all select 'platform_owner_global_read'::text, exists(select 1 from pg_policies where schemaname='public' and tablename='activity_logs' and policyname='saas_platform_owner_activity_logs_select'), 'El dueño de plataforma puede auditar globalmente'::text; $function$;
SET LOCAL check_function_bodies = true;


-- 4. Defaults de columnas (incluye funciones de contexto/tenant definidas arriba)
ALTER TABLE private.gps_capture_events ALTER COLUMN details SET DEFAULT '{}'::jsonb;
ALTER TABLE private.gps_capture_events ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE private.gps_capture_events ALTER COLUMN recorded_at SET DEFAULT now();
ALTER TABLE private.gps_gate_settings ALTER COLUMN enabled SET DEFAULT false;
ALTER TABLE private.gps_session_attestations ALTER COLUMN recorded_at SET DEFAULT now();
ALTER TABLE public.activity_logs ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.activity_logs ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.activity_logs ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.activity_logs ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.activity_logs ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.allowed_emails ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.allowed_emails ALTER COLUMN ad_synced SET DEFAULT false;
ALTER TABLE public.allowed_emails ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.allowed_emails ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.allowed_emails ALTER COLUMN must_change_password SET DEFAULT false;
ALTER TABLE public.allowed_emails ALTER COLUMN permissions SET DEFAULT '{}'::jsonb;
ALTER TABLE public.allowed_emails ALTER COLUMN role SET DEFAULT 'member'::text;
ALTER TABLE public.ast_logs ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.ast_logs ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.ast_logs ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.ast_logs ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.ast_logs ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.attendance_rectifications ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.attendance_rectifications ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.attendance_rectifications ALTER COLUMN requested_by SET DEFAULT current_user_email();
ALTER TABLE public.attendance_rectifications ALTER COLUMN status SET DEFAULT 'pendiente'::text;
ALTER TABLE public.attendance_rectifications ALTER COLUMN tenant_id SET DEFAULT current_tenant_id();
ALTER TABLE public.attendance_reports ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.attendance_reports ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.attendance_reports ALTER COLUMN summary SET DEFAULT '{}'::jsonb;
ALTER TABLE public.attendance_reports ALTER COLUMN tenant_id SET DEFAULT current_tenant_id();
ALTER TABLE public.attendance_reports ALTER COLUMN worker_status SET DEFAULT 'pendiente'::text;
ALTER TABLE public.attendance_time_sync ALTER COLUMN checked_at SET DEFAULT now();
ALTER TABLE public.attendance_time_sync ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.attendance_time_sync ALTER COLUMN source SET DEFAULT 'SHOA'::text;
ALTER TABLE public.attendance_time_sync ALTER COLUMN within_tolerance SET DEFAULT false;
ALTER TABLE public.brain_graph_layout ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.brain_graph_layout ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.brain_graph_layout ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.brain_graph_layout ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.brain_graph_layout ALTER COLUMN pinned SET DEFAULT false;
ALTER TABLE public.brain_graph_layout ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.brain_graph_layout ALTER COLUMN x SET DEFAULT 0;
ALTER TABLE public.brain_graph_layout ALTER COLUMN y SET DEFAULT 0;
ALTER TABLE public.brain_graph_layout ALTER COLUMN z SET DEFAULT 0;
ALTER TABLE public.brain_graph_links ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.brain_graph_links ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.brain_graph_links ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.brain_graph_links ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.brain_graph_links ALTER COLUMN kind SET DEFAULT 'related'::text;
ALTER TABLE public.brain_graph_links ALTER COLUMN source SET DEFAULT ''::text;
ALTER TABLE public.brain_graph_links ALTER COLUMN target SET DEFAULT ''::text;
ALTER TABLE public.brain_graph_links ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.brain_graph_nodes ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.brain_graph_nodes ALTER COLUMN category SET DEFAULT 'system'::text;
ALTER TABLE public.brain_graph_nodes ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.brain_graph_nodes ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.brain_graph_nodes ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.brain_graph_nodes ALTER COLUMN lines SET DEFAULT 0;
ALTER TABLE public.brain_graph_nodes ALTER COLUMN path SET DEFAULT ''::text;
ALTER TABLE public.brain_graph_nodes ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.circular_acknowledgments ALTER COLUMN acknowledged_at SET DEFAULT now();
ALTER TABLE public.circular_acknowledgments ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.circular_acknowledgments ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.circular_acknowledgments ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.circular_acknowledgments ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.circular_acknowledgments ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.circulars ALTER COLUMN ack_required SET DEFAULT false;
ALTER TABLE public.circulars ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.circulars ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.circulars ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.circulars ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.circulars ALTER COLUMN published_at SET DEFAULT now();
ALTER TABLE public.circulars ALTER COLUMN target_audience SET DEFAULT 'todos'::text;
ALTER TABLE public.circulars ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.cloud_documents ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.cloud_documents ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.cloud_documents ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.cloud_documents ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.cloud_documents ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.correction_requests ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.correction_requests ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.correction_requests ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.correction_requests ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.correction_requests ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.cphs_meetings ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.cphs_meetings ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.cphs_meetings ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.cphs_meetings ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.cphs_meetings ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.customers ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.customers ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.customers ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.customers ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.customers ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.daily_shifts ALTER COLUMN ast_signed SET DEFAULT false;
ALTER TABLE public.daily_shifts ALTER COLUMN attendance_status SET DEFAULT 'Presente'::text;
ALTER TABLE public.daily_shifts ALTER COLUMN calculated_hht SET DEFAULT 8;
ALTER TABLE public.daily_shifts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.daily_shifts ALTER COLUMN date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.daily_shifts ALTER COLUMN epp_inicio SET DEFAULT '{}'::jsonb;
ALTER TABLE public.daily_shifts ALTER COLUMN epp_termino SET DEFAULT '{}'::jsonb;
ALTER TABLE public.daily_shifts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.daily_shifts ALTER COLUMN shift_name SET DEFAULT 'Turno 1'::text;
ALTER TABLE public.data_consent ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.data_consent ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.data_consent ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.data_consent ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.data_consent ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.data_rights_requests ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.data_rights_requests ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.data_rights_requests ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.data_rights_requests ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.data_rights_requests ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.departments ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.departments ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_deliveries ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.epp_deliveries ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.epp_deliveries ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.epp_deliveries ALTER COLUMN delivery_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.epp_deliveries ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_deliveries ALTER COLUMN quantity SET DEFAULT 1;
ALTER TABLE public.epp_deliveries ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.epp_items ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.epp_items ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.epp_items ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_items ALTER COLUMN name SET DEFAULT ''::text;
ALTER TABLE public.epp_logs ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.epp_logs ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.epp_logs ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.epp_logs ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_logs ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.epp_returns ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.epp_returns ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_returns ALTER COLUMN quantity SET DEFAULT 1;
ALTER TABLE public.epp_returns ALTER COLUMN return_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.epp_stock ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.epp_stock ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.epp_stock ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.epp_stock ALTER COLUMN min_quantity SET DEFAULT 0;
ALTER TABLE public.epp_stock ALTER COLUMN quantity SET DEFAULT 0;
ALTER TABLE public.external_services ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.external_services ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.external_services ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.external_services ALTER COLUMN monthly_cost SET DEFAULT 0;
ALTER TABLE public.external_services ALTER COLUMN status SET DEFAULT 'activo'::text;
ALTER TABLE public.finiquito_records ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN base_salary SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.finiquito_records ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.finiquito_records ALTER COLUMN gratificacion SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.finiquito_records ALTER COLUMN indemnizacion_anios_servicio SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN indemnizacion_sustitutiva SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN months_of_service SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN total_finiquito SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.finiquito_records ALTER COLUMN vacaciones_no_gozadas SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN vacation_days_pending SET DEFAULT 0;
ALTER TABLE public.finiquito_records ALTER COLUMN years_of_service SET DEFAULT 0;
ALTER TABLE public.harassment_reports ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.harassment_reports ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.harassment_reports ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.harassment_reports ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.harassment_reports ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.hhc_plan ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.hhc_plan ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.hhc_plan ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.hhc_plan ALTER COLUMN executed_hours SET DEFAULT 0;
ALTER TABLE public.hhc_plan ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.hhc_plan ALTER COLUMN planned_hours SET DEFAULT 0;
ALTER TABLE public.hhc_plan ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.honeytokens ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.honeytokens ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.honeytokens ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.honeytokens ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.honeytokens ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.incidents_ds44 ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.incidents_ds44 ALTER COLUMN days_charge SET DEFAULT 0;
ALTER TABLE public.incidents_ds44 ALTER COLUMN days_lost SET DEFAULT 0;
ALTER TABLE public.incidents_ds44 ALTER COLUMN event_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.incidents_ds44 ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.incidents_ds44 ALTER COLUMN severity SET DEFAULT 'Leve'::text;
ALTER TABLE public.incidents_ds44 ALTER COLUMN type SET DEFAULT 'Casi-accidente'::text;
ALTER TABLE public.internal_loans ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.internal_loans ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.internal_loans ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.internal_loans ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.internal_loans ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.invoice_items ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.invoice_items ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.invoice_items ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.invoice_items ALTER COLUMN exemption_flag SET DEFAULT false;
ALTER TABLE public.invoice_items ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.invoice_items ALTER COLUMN line_number SET DEFAULT 1;
ALTER TABLE public.invoice_items ALTER COLUMN line_subtotal SET DEFAULT 0;
ALTER TABLE public.invoice_items ALTER COLUMN line_total SET DEFAULT 0;
ALTER TABLE public.invoice_items ALTER COLUMN quantity SET DEFAULT 1;
ALTER TABLE public.invoice_items ALTER COLUMN unit_price SET DEFAULT 0;
ALTER TABLE public.invoice_items ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.invoices ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.invoices ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.invoices ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.invoices ALTER COLUMN document_type SET DEFAULT 'factura_electronica'::text;
ALTER TABLE public.invoices ALTER COLUMN exempt_amount SET DEFAULT 0;
ALTER TABLE public.invoices ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.invoices ALTER COLUMN issue_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.invoices ALTER COLUMN sii_status SET DEFAULT 'no_enviada'::text;
ALTER TABLE public.invoices ALTER COLUMN subtotal SET DEFAULT 0;
ALTER TABLE public.invoices ALTER COLUMN tax_amount SET DEFAULT 0;
ALTER TABLE public.invoices ALTER COLUMN tax_rate SET DEFAULT 19;
ALTER TABLE public.invoices ALTER COLUMN total SET DEFAULT 0;
ALTER TABLE public.invoices ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.iper_entries ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.iper_entries ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.iper_entries ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.iper_entries ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.iper_entries ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.iso_audits ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.iso_audits ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.iso_audits ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.iso_audits ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.iso_audits ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.login_attempts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.login_attempts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.login_attempts ALTER COLUMN success SET DEFAULT false;
ALTER TABLE public.medical_licenses ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.medical_licenses ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.medical_licenses ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.medical_licenses ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.medical_licenses ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.payroll_items ALTER COLUMN afp_deduction SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN base_salary_amount SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN bonus_amount SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN bonuses_detail SET DEFAULT '[]'::jsonb;
ALTER TABLE public.payroll_items ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.payroll_items ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.payroll_items ALTER COLUMN days_absent SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN days_license SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN days_permission SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN days_present SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN deductions_detail SET DEFAULT '[]'::jsonb;
ALTER TABLE public.payroll_items ALTER COLUMN gross_income SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN health_deduction SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.payroll_items ALTER COLUMN meal_allowance_amount SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN mobility_allowance_amount SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN net_pay SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN other_deductions SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN overtime_hours SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN regular_hours SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN tax_deduction SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN taxable_income SET DEFAULT 0;
ALTER TABLE public.payroll_items ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.payroll_periods ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.payroll_periods ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.payroll_periods ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.payroll_periods ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.payroll_periods ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.performance_evaluations ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.performance_evaluations ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.performance_evaluations ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.performance_evaluations ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.performance_evaluations ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.performance_feedback ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.performance_feedback ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.performance_feedback ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.performance_feedback ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.performance_feedback ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.performance_objectives ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.performance_objectives ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.performance_objectives ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.performance_objectives ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.performance_objectives ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.public_landing_settings ALTER COLUMN id SET DEFAULT 1;
ALTER TABLE public.public_landing_settings ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.public_landing_settings ALTER COLUMN visual_assets SET DEFAULT '{}'::jsonb;
ALTER TABLE public.purchase_order_items ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.purchase_order_items ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.purchase_order_items ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.purchase_order_items ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.purchase_order_items ALTER COLUMN line_number SET DEFAULT 1;
ALTER TABLE public.purchase_order_items ALTER COLUMN line_total SET DEFAULT 0;
ALTER TABLE public.purchase_order_items ALTER COLUMN quantity SET DEFAULT 1;
ALTER TABLE public.purchase_order_items ALTER COLUMN received_qty SET DEFAULT 0;
ALTER TABLE public.purchase_order_items ALTER COLUMN unit_price SET DEFAULT 0;
ALTER TABLE public.purchase_order_items ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.purchase_orders ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.purchase_orders ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.purchase_orders ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.purchase_orders ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.purchase_orders ALTER COLUMN issue_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.purchase_orders ALTER COLUMN received_amount SET DEFAULT 0;
ALTER TABLE public.purchase_orders ALTER COLUMN subtotal SET DEFAULT 0;
ALTER TABLE public.purchase_orders ALTER COLUMN tax_amount SET DEFAULT 0;
ALTER TABLE public.purchase_orders ALTER COLUMN tax_rate SET DEFAULT 19;
ALTER TABLE public.purchase_orders ALTER COLUMN total SET DEFAULT 0;
ALTER TABLE public.purchase_orders ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.qr_scan_events ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.qr_scan_events ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.qr_scan_events ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.qr_scan_events ALTER COLUMN gps_missing SET DEFAULT false;
ALTER TABLE public.qr_scan_events ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.qr_scan_events ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.qr_scan_events ALTER COLUMN validated SET DEFAULT true;
ALTER TABLE public.quote_items ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.quote_items ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.quote_items ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.quote_items ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.quote_items ALTER COLUMN line_number SET DEFAULT 1;
ALTER TABLE public.quote_items ALTER COLUMN line_total SET DEFAULT 0;
ALTER TABLE public.quote_items ALTER COLUMN quantity SET DEFAULT 1;
ALTER TABLE public.quote_items ALTER COLUMN unit_price SET DEFAULT 0;
ALTER TABLE public.quote_items ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.quotes ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.quotes ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.quotes ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.quotes ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.quotes ALTER COLUMN issue_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.quotes ALTER COLUMN subtotal SET DEFAULT 0;
ALTER TABLE public.quotes ALTER COLUMN tax_amount SET DEFAULT 0;
ALTER TABLE public.quotes ALTER COLUMN tax_rate SET DEFAULT 19;
ALTER TABLE public.quotes ALTER COLUMN total SET DEFAULT 0;
ALTER TABLE public.quotes ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_billing_notices ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_billing_notices ALTER COLUMN description SET DEFAULT 'Servicio SaaS y soporte mensual'::text;
ALTER TABLE public.saas_billing_notices ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_billing_notices ALTER COLUMN issue_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.saas_billing_notices ALTER COLUMN metadata SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_billing_notices ALTER COLUMN net_amount SET DEFAULT 0;
ALTER TABLE public.saas_billing_notices ALTER COLUMN status SET DEFAULT 'pending'::text;
ALTER TABLE public.saas_billing_notices ALTER COLUMN tax_amount SET DEFAULT 0;
ALTER TABLE public.saas_billing_notices ALTER COLUMN tax_rate SET DEFAULT 0.19;
ALTER TABLE public.saas_billing_notices ALTER COLUMN total_amount SET DEFAULT 0;
ALTER TABLE public.saas_billing_notices ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_customer_accounts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_customer_accounts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_customer_accounts ALTER COLUMN iva_amount SET DEFAULT 0;
ALTER TABLE public.saas_customer_accounts ALTER COLUMN monthly_amount SET DEFAULT 0;
ALTER TABLE public.saas_customer_accounts ALTER COLUMN payment_status SET DEFAULT 'pendiente'::text;
ALTER TABLE public.saas_customer_accounts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_customer_notifications ALTER COLUMN channel SET DEFAULT 'in_app'::text;
ALTER TABLE public.saas_customer_notifications ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_customer_notifications ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_customer_notifications ALTER COLUMN metadata SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_customer_notifications ALTER COLUMN priority SET DEFAULT 'normal'::text;
ALTER TABLE public.saas_customer_notifications ALTER COLUMN title SET DEFAULT 'Aviso del desarrollador'::text;
ALTER TABLE public.saas_data_assets ALTER COLUMN contains_personal_data SET DEFAULT false;
ALTER TABLE public.saas_data_assets ALTER COLUMN contains_sensitive_data SET DEFAULT false;
ALTER TABLE public.saas_data_assets ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_data_assets ALTER COLUMN data_category SET DEFAULT 'other'::text;
ALTER TABLE public.saas_data_assets ALTER COLUMN has_backup SET DEFAULT false;
ALTER TABLE public.saas_data_assets ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_data_assets ALTER COLUMN legal_hold SET DEFAULT false;
ALTER TABLE public.saas_data_assets ALTER COLUMN record_count SET DEFAULT 0;
ALTER TABLE public.saas_data_assets ALTER COLUMN sensitivity_level SET DEFAULT 'internal'::text;
ALTER TABLE public.saas_data_assets ALTER COLUMN status SET DEFAULT 'pending_review'::text;
ALTER TABLE public.saas_data_assets ALTER COLUMN storage_bytes SET DEFAULT 0;
ALTER TABLE public.saas_data_assets ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_data_audit_events ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_data_audit_events ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_data_audit_events ALTER COLUMN metadata SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_data_audit_events ALTER COLUMN outcome SET DEFAULT 'success'::text;
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN document_review_status SET DEFAULT 'pending'::text;
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN has_personal_data SET DEFAULT false;
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN has_sensitive_data SET DEFAULT false;
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN maturity_level SET DEFAULT 'initial'::text;
ALTER TABLE public.saas_data_governance_profiles ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_data_incidents ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_data_incidents ALTER COLUMN detected_at SET DEFAULT now();
ALTER TABLE public.saas_data_incidents ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_data_incidents ALTER COLUMN severity SET DEFAULT 'medium'::text;
ALTER TABLE public.saas_data_incidents ALTER COLUMN status SET DEFAULT 'open'::text;
ALTER TABLE public.saas_data_incidents ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_data_requests ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_data_requests ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_data_requests ALTER COLUMN status SET DEFAULT 'requested'::text;
ALTER TABLE public.saas_data_requests ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_demo_operators ALTER COLUMN access_mode SET DEFAULT 'readonly'::text;
ALTER TABLE public.saas_demo_operators ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.saas_demo_operators ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_demo_operators ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_ip_access_rules ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.saas_ip_access_rules ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_ip_access_rules ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_ip_access_rules ALTER COLUMN priority SET DEFAULT 100;
ALTER TABLE public.saas_ip_access_rules ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_onboarding_deliveries ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_onboarding_deliveries ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_onboarding_deliveries ALTER COLUMN status SET DEFAULT 'draft'::text;
ALTER TABLE public.saas_onboarding_profiles ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_onboarding_profiles ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_onboarding_profiles ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_plans ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.saas_plans ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_plans ALTER COLUMN default_view SET DEFAULT 'dashboard'::text;
ALTER TABLE public.saas_plans ALTER COLUMN feature_keys SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_plans ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_plans ALTER COLUMN sort_order SET DEFAULT 0;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN enabled SET DEFAULT true;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN hero_description SET DEFAULT 'Administra personas, asistencia, turnos, prevención, documentos y procesos internos desde una plataforma SaaS. Configura módulos, permisos e identidad para cada empresa.'::text;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN hero_title SET DEFAULT 'Software multiempresa de RR. HH. y operaciones'::text;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN primary_cta_label SET DEFAULT 'Solicitar una demo'::text;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN singleton SET DEFAULT true;
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_public_landing_settings ALTER COLUMN whatsapp_phone SET DEFAULT '56941228089'::text;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN can_authorize_changes SET DEFAULT false;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN can_view_data SET DEFAULT false;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN contact_type SET DEFAULT 'support'::text;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN is_primary SET DEFAULT false;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN status SET DEFAULT 'active'::text;
ALTER TABLE public.saas_tenant_contacts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_contracts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_contracts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_tenant_contracts ALTER COLUMN metadata SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_tenant_contracts ALTER COLUMN status SET DEFAULT 'active'::text;
ALTER TABLE public.saas_tenant_contracts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_deployments ALTER COLUMN status SET DEFAULT 'active'::text;
ALTER TABLE public.saas_tenant_deployments ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_feature_overrides ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_subscriptions ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_subscriptions ALTER COLUMN plan SET DEFAULT 'basico'::text;
ALTER TABLE public.saas_tenant_subscriptions ALTER COLUMN status SET DEFAULT 'trial'::text;
ALTER TABLE public.saas_tenant_subscriptions ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN active_users SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN api_calls SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN calculated_at SET DEFAULT now();
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN exports_count SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN files_count SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN imports_count SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN processing_errors SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN processing_jobs SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN records_count SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN storage_bytes SET DEFAULT 0;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN usage_breakdown SET DEFAULT '{}'::jsonb;
ALTER TABLE public.saas_tenant_usage_daily ALTER COLUMN webhook_calls SET DEFAULT 0;
ALTER TABLE public.salary_advances ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.salary_advances ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.salary_advances ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.salary_advances ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.salary_advances ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.security_alerts ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.security_alerts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.security_alerts ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.security_alerts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.security_alerts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.security_breach_reports ALTER COLUMN affected_data_types SET DEFAULT '{}'::text[];
ALTER TABLE public.security_breach_reports ALTER COLUMN affected_subjects_count SET DEFAULT 0;
ALTER TABLE public.security_breach_reports ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.security_breach_reports ALTER COLUMN breach_detected_at SET DEFAULT now();
ALTER TABLE public.security_breach_reports ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.security_breach_reports ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.security_breach_reports ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.security_breach_reports ALTER COLUMN severity SET DEFAULT 'media'::text;
ALTER TABLE public.security_breach_reports ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.security_talks ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.security_talks ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.security_talks ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.security_talks ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.security_talks ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.shift_assignments ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.shift_assignments ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.shift_assignments ALTER COLUMN assigned_by_email SET DEFAULT ''::text;
ALTER TABLE public.shift_assignments ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.shift_assignments ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.shift_assignments ALTER COLUMN duration_type SET DEFAULT 'indefinido'::text;
ALTER TABLE public.shift_assignments ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.shift_assignments ALTER COLUMN shift_name SET DEFAULT 'Turno'::text;
ALTER TABLE public.shift_assignments ALTER COLUMN start_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.shift_assignments ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.shift_change_logs ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.shift_change_logs ALTER COLUMN change_type SET DEFAULT 'creacion'::text;
ALTER TABLE public.shift_change_logs ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.shift_change_logs ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.shift_change_logs ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.shift_change_logs ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.shift_definitions ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.shift_definitions ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.shift_definitions ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.shift_definitions ALTER COLUMN cycle SET DEFAULT '7x7'::text;
ALTER TABLE public.shift_definitions ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.shift_definitions ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.shift_definitions ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.suppliers ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.suppliers ALTER COLUMN category SET DEFAULT 'General'::text;
ALTER TABLE public.suppliers ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.suppliers ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.suppliers ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.suppliers ALTER COLUMN is_active SET DEFAULT true;
ALTER TABLE public.suppliers ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.system_config ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.tenant_branding ALTER COLUMN color_theme SET DEFAULT 'blue'::text;
ALTER TABLE public.tenant_branding ALTER COLUMN company_name SET DEFAULT ''::text;
ALTER TABLE public.tenant_branding ALTER COLUMN glass_opacity SET DEFAULT '0.8'::text;
ALTER TABLE public.tenant_branding ALTER COLUMN landing_cta_label SET DEFAULT 'Solicitar una demo'::text;
ALTER TABLE public.tenant_branding ALTER COLUMN landing_enabled SET DEFAULT true;
ALTER TABLE public.tenant_branding ALTER COLUMN logo_url SET DEFAULT ''::text;
ALTER TABLE public.tenant_branding ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.tenant_branding ALTER COLUMN visual_assets SET DEFAULT '{}'::jsonb;
ALTER TABLE public.tenant_memberships ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.tenant_memberships ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.tenant_memberships ALTER COLUMN permissions SET DEFAULT '{}'::jsonb;
ALTER TABLE public.tenant_memberships ALTER COLUMN role SET DEFAULT 'member'::text;
ALTER TABLE public.tenant_role_permission_templates ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.tenant_role_permission_templates ALTER COLUMN permissions SET DEFAULT '{}'::jsonb;
ALTER TABLE public.tenant_role_permission_templates ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.tenant_settings ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.tenant_settings ALTER COLUMN default_view SET DEFAULT 'dashboard'::text;
ALTER TABLE public.tenant_settings ALTER COLUMN modules SET DEFAULT '{}'::jsonb;
ALTER TABLE public.tenant_settings ALTER COLUMN plan SET DEFAULT 'basico'::text;
ALTER TABLE public.tenant_settings ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.tenants ALTER COLUMN active SET DEFAULT true;
ALTER TABLE public.tenants ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.tenants ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.tenants ALTER COLUMN status SET DEFAULT 'activa'::text;
ALTER TABLE public.training_attendance ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.training_attendance ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.training_attendance ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.training_attendance ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.training_attendance ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.trainings_ds44 ALTER COLUMN attendees_rut_list SET DEFAULT '{}'::text[];
ALTER TABLE public.trainings_ds44 ALTER COLUMN completed_hours SET DEFAULT 0;
ALTER TABLE public.trainings_ds44 ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.trainings_ds44 ALTER COLUMN date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.trainings_ds44 ALTER COLUMN hours SET DEFAULT 1;
ALTER TABLE public.trainings_ds44 ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.trainings_ds44 ALTER COLUMN trainer SET DEFAULT ''::text;
ALTER TABLE public.treasury_transactions ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.treasury_transactions ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.treasury_transactions ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.treasury_transactions ALTER COLUMN description SET DEFAULT ''::text;
ALTER TABLE public.treasury_transactions ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.treasury_transactions ALTER COLUMN payment_method SET DEFAULT 'Otro'::text;
ALTER TABLE public.treasury_transactions ALTER COLUMN transaction_date SET DEFAULT CURRENT_DATE;
ALTER TABLE public.treasury_transactions ALTER COLUMN type SET DEFAULT 'egreso'::text;
ALTER TABLE public.user_tenant_context ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.vacation_balances ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.vacation_balances ALTER COLUMN carryover_days SET DEFAULT 0;
ALTER TABLE public.vacation_balances ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.vacation_balances ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.vacation_balances ALTER COLUMN days_available SET DEFAULT 0;
ALTER TABLE public.vacation_balances ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.vacation_balances ALTER COLUMN remaining_days SET DEFAULT 0;
ALTER TABLE public.vacation_balances ALTER COLUMN total_days SET DEFAULT 15;
ALTER TABLE public.vacation_balances ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.vacation_balances ALTER COLUMN used_days SET DEFAULT 0;
ALTER TABLE public.vacation_requests ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.vacation_requests ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.vacation_requests ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.vacation_requests ALTER COLUMN days_requested SET DEFAULT 0;
ALTER TABLE public.vacation_requests ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.vacation_requests ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.vacation_requests ALTER COLUMN year SET DEFAULT (EXTRACT(year FROM CURRENT_DATE))::integer;
ALTER TABLE public.worker_bank_accounts ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.worker_bank_accounts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.worker_bank_accounts ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.worker_bank_accounts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.worker_bank_accounts ALTER COLUMN is_active SET DEFAULT true;
ALTER TABLE public.worker_bank_accounts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.worker_discounts ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.worker_discounts ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.worker_discounts ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.worker_discounts ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.worker_discounts ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.worker_documents ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.worker_documents ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.worker_documents ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.worker_documents ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.worker_documents ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.worker_payment_statements ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.worker_payment_statements ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.worker_payment_statements ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.worker_payment_statements ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.worker_payment_statements ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.worker_requests ALTER COLUMN amount SET DEFAULT 0;
ALTER TABLE public.worker_requests ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.worker_requests ALTER COLUMN data SET DEFAULT '{}'::jsonb;
ALTER TABLE public.worker_requests ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.worker_requests ALTER COLUMN updated_at SET DEFAULT now();
ALTER TABLE public.workers ALTER COLUMN "position" SET DEFAULT ''::text;
ALTER TABLE public.workers ALTER COLUMN base_salary SET DEFAULT 0;
ALTER TABLE public.workers ALTER COLUMN contract_status SET DEFAULT 'Vigente'::text;
ALTER TABLE public.workers ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.workers ALTER COLUMN hourly_rate SET DEFAULT 0;
ALTER TABLE public.workers ALTER COLUMN id SET DEFAULT gen_random_uuid();
ALTER TABLE public.workers ALTER COLUMN meal_allowance SET DEFAULT 0;
ALTER TABLE public.workers ALTER COLUMN mobility_allowance SET DEFAULT 0;
ALTER TABLE public.workers ALTER COLUMN overtime_rate SET DEFAULT 0;
ALTER TABLE public.workers ALTER COLUMN shift_cycle SET DEFAULT '7x7'::text;
ALTER TABLE public.workers ALTER COLUMN status SET DEFAULT 'ACTIVO'::text;
ALTER TABLE public.workers ALTER COLUMN updated_at SET DEFAULT now();


-- 5. Constraints (PK, FK, UNIQUE y CHECK)
ALTER TABLE private.gps_capture_events ADD CONSTRAINT gps_capture_events_pkey PRIMARY KEY (id);
ALTER TABLE private.gps_capture_events ADD CONSTRAINT gps_capture_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE private.gps_gate_settings ADD CONSTRAINT gps_gate_settings_id_check CHECK (id = 1);
ALTER TABLE private.gps_gate_settings ADD CONSTRAINT gps_gate_settings_pkey PRIMARY KEY (id);
ALTER TABLE private.gps_session_attestations ADD CONSTRAINT gps_session_attestations_accuracy_m_check CHECK (accuracy_m >= 0::double precision AND (accuracy_m::text <> ALL (ARRAY['NaN'::text, 'Infinity'::text, '-Infinity'::text])));
ALTER TABLE private.gps_session_attestations ADD CONSTRAINT gps_session_attestations_latitude_check CHECK (latitude >= '-90'::integer::double precision AND latitude <= 90::double precision);
ALTER TABLE private.gps_session_attestations ADD CONSTRAINT gps_session_attestations_longitude_check CHECK (longitude >= '-180'::integer::double precision AND longitude <= 180::double precision);
ALTER TABLE private.gps_session_attestations ADD CONSTRAINT gps_session_attestations_pkey PRIMARY KEY (user_id, session_id);
ALTER TABLE private.gps_session_attestations ADD CONSTRAINT gps_session_attestations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.activity_logs ADD CONSTRAINT activity_logs_pkey PRIMARY KEY (id);
ALTER TABLE public.activity_logs ADD CONSTRAINT activity_logs_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.activity_logs ADD CONSTRAINT activity_logs_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.allowed_emails ADD CONSTRAINT allowed_emails_email_key UNIQUE (email);
ALTER TABLE public.allowed_emails ADD CONSTRAINT allowed_emails_pkey PRIMARY KEY (id);
ALTER TABLE public.allowed_emails ADD CONSTRAINT allowed_emails_role_check CHECK (role = ANY (ARRAY['superadmin'::text, 'developer'::text, 'company_owner'::text, 'human_resources'::text, 'admin'::text, 'manager'::text, 'prevencionista'::text, 'operador'::text, 'worker'::text]));
ALTER TABLE public.allowed_emails ADD CONSTRAINT allowed_emails_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.ast_logs ADD CONSTRAINT ast_logs_pkey PRIMARY KEY (id);
ALTER TABLE public.ast_logs ADD CONSTRAINT ast_logs_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.ast_logs ADD CONSTRAINT ast_logs_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_pkey PRIMARY KEY (id);
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_reason_check CHECK (length(reason) >= 5 AND length(reason) <= 1000);
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_scan_event_id_fkey FOREIGN KEY (scan_event_id) REFERENCES qr_scan_events(id);
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_status_check CHECK (status = ANY (ARRAY['pendiente'::text, 'aceptada'::text, 'rechazada'::text]));
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id);
ALTER TABLE public.attendance_rectifications ADD CONSTRAINT attendance_rectifications_worker_rut_nonempty_check CHECK (NULLIF(regexp_replace(upper(btrim(worker_rut)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) IS NOT NULL);
ALTER TABLE public.attendance_reports ADD CONSTRAINT attendance_reports_period_type_check CHECK (period_type = ANY (ARRAY['semanal'::text, 'mensual'::text]));
ALTER TABLE public.attendance_reports ADD CONSTRAINT attendance_reports_pkey PRIMARY KEY (id);
ALTER TABLE public.attendance_reports ADD CONSTRAINT attendance_reports_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id);
ALTER TABLE public.attendance_reports ADD CONSTRAINT attendance_reports_tenant_id_worker_rut_period_type_period__key UNIQUE (tenant_id, worker_rut, period_type, period_start);
ALTER TABLE public.attendance_reports ADD CONSTRAINT attendance_reports_worker_status_check CHECK (worker_status = ANY (ARRAY['pendiente'::text, 'conforme'::text, 'observado'::text]));
ALTER TABLE public.attendance_time_sync ADD CONSTRAINT attendance_time_sync_pkey PRIMARY KEY (id);
ALTER TABLE public.brain_graph_layout ADD CONSTRAINT brain_graph_layout_pkey PRIMARY KEY (id);
ALTER TABLE public.brain_graph_layout ADD CONSTRAINT brain_graph_layout_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.brain_graph_layout ADD CONSTRAINT brain_graph_layout_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.brain_graph_links ADD CONSTRAINT brain_graph_links_pkey PRIMARY KEY (id);
ALTER TABLE public.brain_graph_links ADD CONSTRAINT brain_graph_links_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.brain_graph_links ADD CONSTRAINT brain_graph_links_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.brain_graph_nodes ADD CONSTRAINT brain_graph_nodes_pkey PRIMARY KEY (id);
ALTER TABLE public.brain_graph_nodes ADD CONSTRAINT brain_graph_nodes_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.brain_graph_nodes ADD CONSTRAINT brain_graph_nodes_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.circular_acknowledgments ADD CONSTRAINT circular_acknowledgments_circular_fk FOREIGN KEY (circular_id) REFERENCES circulars(id) ON DELETE CASCADE;
ALTER TABLE public.circular_acknowledgments ADD CONSTRAINT circular_acknowledgments_pkey PRIMARY KEY (id);
ALTER TABLE public.circular_acknowledgments ADD CONSTRAINT circular_acknowledgments_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.circular_acknowledgments ADD CONSTRAINT circular_acknowledgments_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.circulars ADD CONSTRAINT circulars_department_fk FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL;
ALTER TABLE public.circulars ADD CONSTRAINT circulars_pkey PRIMARY KEY (id);
ALTER TABLE public.circulars ADD CONSTRAINT circulars_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.circulars ADD CONSTRAINT circulars_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.cloud_documents ADD CONSTRAINT cloud_documents_pkey PRIMARY KEY (id);
ALTER TABLE public.cloud_documents ADD CONSTRAINT cloud_documents_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.cloud_documents ADD CONSTRAINT cloud_documents_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.correction_requests ADD CONSTRAINT correction_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.correction_requests ADD CONSTRAINT correction_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.correction_requests ADD CONSTRAINT correction_requests_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.cphs_meetings ADD CONSTRAINT cphs_meetings_pkey PRIMARY KEY (id);
ALTER TABLE public.cphs_meetings ADD CONSTRAINT cphs_meetings_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.cphs_meetings ADD CONSTRAINT cphs_meetings_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.customers ADD CONSTRAINT customers_pkey PRIMARY KEY (id);
ALTER TABLE public.customers ADD CONSTRAINT customers_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.customers ADD CONSTRAINT customers_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.daily_shifts ADD CONSTRAINT daily_shifts_pkey PRIMARY KEY (id);
ALTER TABLE public.daily_shifts ADD CONSTRAINT daily_shifts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.daily_shifts ADD CONSTRAINT daily_shifts_tenant_id_worker_rut_date_key UNIQUE (tenant_id, worker_rut, date);
ALTER TABLE public.daily_shifts ADD CONSTRAINT daily_shifts_tenant_id_worker_rut_fkey FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut) ON DELETE CASCADE;
ALTER TABLE public.daily_shifts ADD CONSTRAINT daily_shifts_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.data_consent ADD CONSTRAINT data_consent_pkey PRIMARY KEY (id);
ALTER TABLE public.data_consent ADD CONSTRAINT data_consent_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.data_consent ADD CONSTRAINT data_consent_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.data_rights_requests ADD CONSTRAINT data_rights_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.data_rights_requests ADD CONSTRAINT data_rights_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.data_rights_requests ADD CONSTRAINT data_rights_requests_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.departments ADD CONSTRAINT departments_parent_same_tenant_fk FOREIGN KEY (tenant_id, parent_department_id) REFERENCES departments(tenant_id, id);
ALTER TABLE public.departments ADD CONSTRAINT departments_pkey PRIMARY KEY (id);
ALTER TABLE public.departments ADD CONSTRAINT departments_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.departments ADD CONSTRAINT departments_tenant_id_id_key UNIQUE (tenant_id, id);
ALTER TABLE public.epp_deliveries ADD CONSTRAINT epp_deliveries_pkey PRIMARY KEY (id);
ALTER TABLE public.epp_deliveries ADD CONSTRAINT epp_deliveries_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.epp_deliveries ADD CONSTRAINT epp_deliveries_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.epp_items ADD CONSTRAINT epp_items_pkey PRIMARY KEY (id);
ALTER TABLE public.epp_items ADD CONSTRAINT epp_items_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.epp_logs ADD CONSTRAINT epp_logs_pkey PRIMARY KEY (id);
ALTER TABLE public.epp_logs ADD CONSTRAINT epp_logs_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.epp_logs ADD CONSTRAINT epp_logs_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.epp_returns ADD CONSTRAINT epp_returns_pkey PRIMARY KEY (id);
ALTER TABLE public.epp_returns ADD CONSTRAINT epp_returns_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.epp_returns ADD CONSTRAINT epp_returns_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.epp_stock ADD CONSTRAINT epp_stock_pkey PRIMARY KEY (id);
ALTER TABLE public.epp_stock ADD CONSTRAINT epp_stock_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.external_services ADD CONSTRAINT external_services_pkey PRIMARY KEY (id);
ALTER TABLE public.external_services ADD CONSTRAINT external_services_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.finiquito_records ADD CONSTRAINT finiquito_records_pkey PRIMARY KEY (id);
ALTER TABLE public.finiquito_records ADD CONSTRAINT finiquito_records_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.finiquito_records ADD CONSTRAINT finiquito_records_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.harassment_reports ADD CONSTRAINT harassment_reports_pkey PRIMARY KEY (id);
ALTER TABLE public.harassment_reports ADD CONSTRAINT harassment_reports_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.harassment_reports ADD CONSTRAINT harassment_reports_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.hhc_plan ADD CONSTRAINT hhc_plan_pkey PRIMARY KEY (id);
ALTER TABLE public.hhc_plan ADD CONSTRAINT hhc_plan_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.hhc_plan ADD CONSTRAINT hhc_plan_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.honeytokens ADD CONSTRAINT honeytokens_pkey PRIMARY KEY (id);
ALTER TABLE public.honeytokens ADD CONSTRAINT honeytokens_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.honeytokens ADD CONSTRAINT honeytokens_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.incidents_ds44 ADD CONSTRAINT incidents_ds44_pkey PRIMARY KEY (id);
ALTER TABLE public.incidents_ds44 ADD CONSTRAINT incidents_ds44_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.incidents_ds44 ADD CONSTRAINT incidents_ds44_tenant_id_worker_rut_fkey FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.incidents_ds44 ADD CONSTRAINT incidents_ds44_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.internal_loans ADD CONSTRAINT internal_loans_pkey PRIMARY KEY (id);
ALTER TABLE public.internal_loans ADD CONSTRAINT internal_loans_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.internal_loans ADD CONSTRAINT internal_loans_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.invoice_items ADD CONSTRAINT invoice_items_invoice_fk FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE;
ALTER TABLE public.invoice_items ADD CONSTRAINT invoice_items_pkey PRIMARY KEY (id);
ALTER TABLE public.invoice_items ADD CONSTRAINT invoice_items_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.invoice_items ADD CONSTRAINT invoice_items_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.invoices ADD CONSTRAINT invoices_customer_fk FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL;
ALTER TABLE public.invoices ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);
ALTER TABLE public.invoices ADD CONSTRAINT invoices_quote_fk FOREIGN KEY (quote_id) REFERENCES quotes(id) ON DELETE SET NULL;
ALTER TABLE public.invoices ADD CONSTRAINT invoices_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.invoices ADD CONSTRAINT invoices_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.iper_entries ADD CONSTRAINT iper_entries_pkey PRIMARY KEY (id);
ALTER TABLE public.iper_entries ADD CONSTRAINT iper_entries_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.iper_entries ADD CONSTRAINT iper_entries_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.iso_audits ADD CONSTRAINT iso_audits_pkey PRIMARY KEY (id);
ALTER TABLE public.iso_audits ADD CONSTRAINT iso_audits_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.iso_audits ADD CONSTRAINT iso_audits_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.login_attempts ADD CONSTRAINT login_attempts_pkey PRIMARY KEY (id);
ALTER TABLE public.login_attempts ADD CONSTRAINT login_attempts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE SET NULL;
ALTER TABLE public.medical_licenses ADD CONSTRAINT medical_licenses_pkey PRIMARY KEY (id);
ALTER TABLE public.medical_licenses ADD CONSTRAINT medical_licenses_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.medical_licenses ADD CONSTRAINT medical_licenses_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.payroll_items ADD CONSTRAINT payroll_items_period_same_tenant_fk FOREIGN KEY (tenant_id, period_id) REFERENCES payroll_periods(tenant_id, id);
ALTER TABLE public.payroll_items ADD CONSTRAINT payroll_items_period_worker_unique UNIQUE (period_id, worker_rut);
ALTER TABLE public.payroll_items ADD CONSTRAINT payroll_items_pkey PRIMARY KEY (id);
ALTER TABLE public.payroll_items ADD CONSTRAINT payroll_items_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.payroll_items ADD CONSTRAINT payroll_items_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.payroll_periods ADD CONSTRAINT payroll_periods_pkey PRIMARY KEY (id);
ALTER TABLE public.payroll_periods ADD CONSTRAINT payroll_periods_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.payroll_periods ADD CONSTRAINT payroll_periods_tenant_id_unique UNIQUE (tenant_id, id);
ALTER TABLE public.payroll_periods ADD CONSTRAINT payroll_periods_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.performance_evaluations ADD CONSTRAINT performance_evaluations_pkey PRIMARY KEY (id);
ALTER TABLE public.performance_evaluations ADD CONSTRAINT performance_evaluations_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.performance_evaluations ADD CONSTRAINT performance_evaluations_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.performance_feedback ADD CONSTRAINT performance_feedback_pkey PRIMARY KEY (id);
ALTER TABLE public.performance_feedback ADD CONSTRAINT performance_feedback_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.performance_feedback ADD CONSTRAINT performance_feedback_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.performance_objectives ADD CONSTRAINT performance_objectives_pkey PRIMARY KEY (id);
ALTER TABLE public.performance_objectives ADD CONSTRAINT performance_objectives_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.performance_objectives ADD CONSTRAINT performance_objectives_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.public_landing_settings ADD CONSTRAINT public_landing_settings_id_check CHECK (id = 1);
ALTER TABLE public.public_landing_settings ADD CONSTRAINT public_landing_settings_pkey PRIMARY KEY (id);
ALTER TABLE public.public_landing_settings ADD CONSTRAINT public_landing_settings_visual_assets_check CHECK (jsonb_typeof(visual_assets) = 'object'::text);
ALTER TABLE public.purchase_order_items ADD CONSTRAINT purchase_order_items_order_fk FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(id) ON DELETE CASCADE;
ALTER TABLE public.purchase_order_items ADD CONSTRAINT purchase_order_items_pkey PRIMARY KEY (id);
ALTER TABLE public.purchase_order_items ADD CONSTRAINT purchase_order_items_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.purchase_order_items ADD CONSTRAINT purchase_order_items_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.purchase_orders ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (id);
ALTER TABLE public.purchase_orders ADD CONSTRAINT purchase_orders_supplier_fk FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
ALTER TABLE public.purchase_orders ADD CONSTRAINT purchase_orders_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.purchase_orders ADD CONSTRAINT purchase_orders_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.qr_scan_events ADD CONSTRAINT qr_scan_events_pkey PRIMARY KEY (id);
ALTER TABLE public.qr_scan_events ADD CONSTRAINT qr_scan_events_scan_type_check CHECK (scan_type = ANY (ARRAY['entrada'::text, 'salida'::text, 'almuerzo_inicio'::text, 'almuerzo_termino'::text, 'terreno_salida'::text, 'terreno_llegada'::text]));
ALTER TABLE public.qr_scan_events ADD CONSTRAINT qr_scan_events_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.qr_scan_events ADD CONSTRAINT qr_scan_events_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.quote_items ADD CONSTRAINT quote_items_pkey PRIMARY KEY (id);
ALTER TABLE public.quote_items ADD CONSTRAINT quote_items_quote_fk FOREIGN KEY (quote_id) REFERENCES quotes(id) ON DELETE CASCADE;
ALTER TABLE public.quote_items ADD CONSTRAINT quote_items_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.quote_items ADD CONSTRAINT quote_items_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.quotes ADD CONSTRAINT quotes_pkey PRIMARY KEY (id);
ALTER TABLE public.quotes ADD CONSTRAINT quotes_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.quotes ADD CONSTRAINT quotes_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_account_id_fkey FOREIGN KEY (account_id) REFERENCES saas_customer_accounts(id) ON DELETE SET NULL;
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_folio_key UNIQUE (folio);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_net_amount_check CHECK (net_amount >= 0::numeric);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_period_valid CHECK (period_end >= period_start);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_status_check CHECK (status = ANY (ARRAY['draft'::text, 'pending'::text, 'paid'::text, 'overdue'::text, 'cancelled'::text]));
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_tax_amount_check CHECK (tax_amount >= 0::numeric);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_tax_rate_check CHECK (tax_rate >= 0::numeric AND tax_rate <= 1::numeric);
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_billing_notices ADD CONSTRAINT saas_billing_notices_total_amount_check CHECK (total_amount >= 0::numeric);
ALTER TABLE public.saas_customer_accounts ADD CONSTRAINT saas_customer_accounts_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_customer_accounts ADD CONSTRAINT saas_customer_accounts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.saas_customer_accounts ADD CONSTRAINT saas_customer_accounts_tenant_id_key UNIQUE (tenant_id);
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_customer_notifications_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_customer_notifications_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_notifications_channel_valid CHECK (channel = 'in_app'::text);
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_notifications_message_nonempty CHECK (char_length(TRIM(BOTH FROM message)) >= 1 AND char_length(TRIM(BOTH FROM message)) <= 10000);
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_notifications_priority_valid CHECK (priority = ANY (ARRAY['normal'::text, 'high'::text, 'urgent'::text]));
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_notifications_template_nonempty CHECK (char_length(TRIM(BOTH FROM template_key)) >= 1 AND char_length(TRIM(BOTH FROM template_key)) <= 80);
ALTER TABLE public.saas_customer_notifications ADD CONSTRAINT saas_notifications_title_nonempty CHECK (char_length(TRIM(BOTH FROM title)) >= 1 AND char_length(TRIM(BOTH FROM title)) <= 200);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_name_check CHECK (length(TRIM(BOTH FROM name)) >= 2 AND length(TRIM(BOTH FROM name)) <= 160);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_record_count_check CHECK (record_count >= 0);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_retention_days_check CHECK (retention_days IS NULL OR retention_days >= 0);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_sensitivity_level_check CHECK (sensitivity_level = ANY (ARRAY['public'::text, 'internal'::text, 'confidential'::text, 'personal'::text, 'sensitive'::text]));
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_status_check CHECK (status = ANY (ARRAY['active'::text, 'paused'::text, 'archived'::text, 'pending_review'::text]));
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_storage_bytes_check CHECK (storage_bytes >= 0);
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_assets ADD CONSTRAINT saas_data_assets_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_audit_events ADD CONSTRAINT saas_data_audit_events_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_audit_events ADD CONSTRAINT saas_data_audit_events_outcome_check CHECK (outcome = ANY (ARRAY['success'::text, 'denied'::text, 'failed'::text]));
ALTER TABLE public.saas_data_audit_events ADD CONSTRAINT saas_data_audit_events_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_data_audit_events ADD CONSTRAINT saas_data_audit_events_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_default_retention_days_check CHECK (default_retention_days IS NULL OR default_retention_days >= 0);
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_document_review_status_check CHECK (document_review_status = ANY (ARRAY['pending'::text, 'in_review'::text, 'verified'::text, 'expired'::text]));
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_maturity_level_check CHECK (maturity_level = ANY (ARRAY['initial'::text, 'developing'::text, 'managed'::text, 'advanced'::text]));
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_tenant_id_key UNIQUE (tenant_id);
ALTER TABLE public.saas_data_governance_profiles ADD CONSTRAINT saas_data_governance_profiles_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_asset_id_fkey FOREIGN KEY (asset_id) REFERENCES saas_data_assets(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_description_check CHECK (length(TRIM(BOTH FROM description)) >= 5 AND length(TRIM(BOTH FROM description)) <= 5000);
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_severity_check CHECK (severity = ANY (ARRAY['low'::text, 'medium'::text, 'high'::text, 'critical'::text]));
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_status_check CHECK (status = ANY (ARRAY['open'::text, 'investigating'::text, 'contained'::text, 'resolved'::text, 'closed'::text]));
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_title_check CHECK (length(TRIM(BOTH FROM title)) >= 3 AND length(TRIM(BOTH FROM title)) <= 200);
ALTER TABLE public.saas_data_incidents ADD CONSTRAINT saas_data_incidents_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_asset_id_fkey FOREIGN KEY (asset_id) REFERENCES saas_data_assets(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_reason_check CHECK (length(TRIM(BOTH FROM reason)) >= 5 AND length(TRIM(BOTH FROM reason)) <= 2000);
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_request_type_check CHECK (request_type = ANY (ARRAY['access'::text, 'rectification'::text, 'suppression'::text, 'opposition'::text, 'portability'::text, 'blocking'::text, 'export'::text, 'archive'::text, 'deletion'::text, 'retention_review'::text]));
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_status_check CHECK (status = ANY (ARRAY['requested'::text, 'under_review'::text, 'approved'::text, 'scheduled'::text, 'completed'::text, 'rejected'::text, 'cancelled'::text]));
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_data_requests ADD CONSTRAINT saas_data_requests_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_demo_operators ADD CONSTRAINT saas_demo_operators_demo_tenant_id_fkey FOREIGN KEY (demo_tenant_id) REFERENCES tenants(id) ON DELETE SET NULL;
ALTER TABLE public.saas_demo_operators ADD CONSTRAINT saas_demo_operators_email_key UNIQUE (email);
ALTER TABLE public.saas_demo_operators ADD CONSTRAINT saas_demo_operators_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_check CHECK (expires_at IS NULL OR expires_at > created_at);
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_label_check CHECK (length(TRIM(BOTH FROM label)) >= 2 AND length(TRIM(BOTH FROM label)) <= 120);
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_mode_check CHECK (mode = ANY (ARRAY['whitelist'::text, 'blacklist'::text]));
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_priority_check CHECK (priority >= 0 AND priority <= 10000);
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_ip_access_rules ADD CONSTRAINT saas_ip_access_rules_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_onboarding_deliveries ADD CONSTRAINT saas_onboarding_deliveries_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_onboarding_deliveries ADD CONSTRAINT saas_onboarding_deliveries_status_check CHECK (status = ANY (ARRAY['draft'::text, 'queued'::text, 'sent'::text, 'failed'::text]));
ALTER TABLE public.saas_onboarding_deliveries ADD CONSTRAINT saas_onboarding_deliveries_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_onboarding_deliveries ADD CONSTRAINT saas_onboarding_delivery_email_valid CHECK (recipient_email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text);
ALTER TABLE public.saas_onboarding_profiles ADD CONSTRAINT saas_onboarding_alternate_email_valid CHECK (alternate_email IS NULL OR alternate_email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text);
ALTER TABLE public.saas_onboarding_profiles ADD CONSTRAINT saas_onboarding_primary_email_valid CHECK (primary_email IS NULL OR primary_email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text);
ALTER TABLE public.saas_onboarding_profiles ADD CONSTRAINT saas_onboarding_profiles_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_onboarding_profiles ADD CONSTRAINT saas_onboarding_profiles_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_onboarding_profiles ADD CONSTRAINT saas_onboarding_profiles_tenant_id_key UNIQUE (tenant_id);
ALTER TABLE public.saas_plans ADD CONSTRAINT saas_plans_code_key UNIQUE (code);
ALTER TABLE public.saas_plans ADD CONSTRAINT saas_plans_default_view_chk CHECK (default_view = ANY (ARRAY['dashboard'::text, 'calendar'::text, 'workers'::text, 'terrain'::text, 'incidents'::text, 'docs'::text, 'trainings'::text, 'shifts'::text, 'indicators'::text, 'iso'::text, 'payroll'::text, 'performance'::text, 'vacations'::text, 'finiquitos'::text, 'securitytalks'::text, 'ipermatrix'::text, 'compliancedocs'::text, 'departments'::text, 'organigrama'::text, 'eppwarehouse'::text, 'treasury'::text, 'commercial'::text, 'medicallicenses'::text, 'communications'::text, 'extendedfinance'::text, 'gdpr'::text, 'harassmentreports'::text, 'securitybreaches'::text]));
ALTER TABLE public.saas_plans ADD CONSTRAINT saas_plans_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_cta_length CHECK (char_length(TRIM(BOTH FROM primary_cta_label)) >= 1 AND char_length(TRIM(BOTH FROM primary_cta_label)) <= 100);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_description_length CHECK (char_length(TRIM(BOTH FROM hero_description)) >= 1 AND char_length(TRIM(BOTH FROM hero_description)) <= 600);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_phone_format CHECK (whatsapp_phone ~ '^[0-9]{8,15}$'::text);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_settings_pkey PRIMARY KEY (singleton);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_settings_singleton_check CHECK (singleton);
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_public_landing_settings ADD CONSTRAINT saas_public_landing_title_length CHECK (char_length(TRIM(BOTH FROM hero_title)) >= 1 AND char_length(TRIM(BOTH FROM hero_title)) <= 180);
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_contact_type_check CHECK (contact_type = ANY (ARRAY['legal_representative'::text, 'administrator'::text, 'it'::text, 'security'::text, 'billing'::text, 'hr_prevention'::text, 'emergency'::text, 'support'::text]));
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_email_check CHECK (email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text);
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_full_name_check CHECK (length(TRIM(BOTH FROM full_name)) >= 2 AND length(TRIM(BOTH FROM full_name)) <= 160);
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_status_check CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text, 'pending_verification'::text]));
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_tenant_contacts ADD CONSTRAINT saas_tenant_contacts_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.saas_tenant_contracts ADD CONSTRAINT saas_tenant_contracts_contract_url_check CHECK (contract_url ~* '^https?://'::text);
ALTER TABLE public.saas_tenant_contracts ADD CONSTRAINT saas_tenant_contracts_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_tenant_contracts ADD CONSTRAINT saas_tenant_contracts_status_check CHECK (status = ANY (ARRAY['draft'::text, 'active'::text, 'expired'::text, 'cancelled'::text]));
ALTER TABLE public.saas_tenant_contracts ADD CONSTRAINT saas_tenant_contracts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_tenant_contracts ADD CONSTRAINT saas_tenant_contracts_title_check CHECK (char_length(TRIM(BOTH FROM title)) >= 1 AND char_length(TRIM(BOTH FROM title)) <= 200);
ALTER TABLE public.saas_tenant_deployments ADD CONSTRAINT saas_tenant_deployments_pkey PRIMARY KEY (tenant_id);
ALTER TABLE public.saas_tenant_deployments ADD CONSTRAINT saas_tenant_deployments_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.saas_tenant_feature_overrides ADD CONSTRAINT saas_tenant_feature_overrides_pkey PRIMARY KEY (tenant_id, feature_key);
ALTER TABLE public.saas_tenant_feature_overrides ADD CONSTRAINT saas_tenant_feature_overrides_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.saas_tenant_subscriptions ADD CONSTRAINT saas_tenant_subscriptions_pkey PRIMARY KEY (tenant_id);
ALTER TABLE public.saas_tenant_subscriptions ADD CONSTRAINT saas_tenant_subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES saas_plans(id) ON DELETE SET NULL;
ALTER TABLE public.saas_tenant_subscriptions ADD CONSTRAINT saas_tenant_subscriptions_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_active_users_check CHECK (active_users >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_api_calls_check CHECK (api_calls >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_exports_count_check CHECK (exports_count >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_files_count_check CHECK (files_count >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_imports_count_check CHECK (imports_count >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_pkey PRIMARY KEY (id);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_processing_errors_check CHECK (processing_errors >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_processing_jobs_check CHECK (processing_jobs >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_records_count_check CHECK (records_count >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_storage_bytes_check CHECK (storage_bytes >= 0);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE RESTRICT;
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_tenant_id_usage_date_key UNIQUE (tenant_id, usage_date);
ALTER TABLE public.saas_tenant_usage_daily ADD CONSTRAINT saas_tenant_usage_daily_webhook_calls_check CHECK (webhook_calls >= 0);
ALTER TABLE public.salary_advances ADD CONSTRAINT salary_advances_pkey PRIMARY KEY (id);
ALTER TABLE public.salary_advances ADD CONSTRAINT salary_advances_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.salary_advances ADD CONSTRAINT salary_advances_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.security_alerts ADD CONSTRAINT security_alerts_pkey PRIMARY KEY (id);
ALTER TABLE public.security_alerts ADD CONSTRAINT security_alerts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.security_alerts ADD CONSTRAINT security_alerts_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.security_breach_reports ADD CONSTRAINT security_breach_reports_pkey PRIMARY KEY (id);
ALTER TABLE public.security_breach_reports ADD CONSTRAINT security_breach_reports_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.security_breach_reports ADD CONSTRAINT security_breach_reports_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.security_talks ADD CONSTRAINT security_talks_pkey PRIMARY KEY (id);
ALTER TABLE public.security_talks ADD CONSTRAINT security_talks_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.security_talks ADD CONSTRAINT security_talks_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_dates_valid CHECK (end_date IS NULL OR end_date >= start_date);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_days_valid CHECK (days_of_week IS NULL OR array_length(days_of_week, 1) >= 1 AND array_length(days_of_week, 1) <= 7 AND days_of_week <@ ARRAY[0, 1, 2, 3, 4, 5, 6]);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_definition_same_tenant_fk FOREIGN KEY (tenant_id, shift_definition_id) REFERENCES shift_definitions(tenant_id, id);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_duration_valid CHECK (duration_type = ANY (ARRAY['indefinido'::text, 'temporal'::text, 'semanal'::text, 'mensual'::text, 'personalizado'::text]));
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_pkey PRIMARY KEY (id);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_shift_name_nonempty CHECK (length(TRIM(BOTH FROM COALESCE(shift_name, ''::text))) > 0);
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.shift_change_logs ADD CONSTRAINT shift_change_logs_pkey PRIMARY KEY (id);
ALTER TABLE public.shift_change_logs ADD CONSTRAINT shift_change_logs_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.shift_change_logs ADD CONSTRAINT shift_change_logs_type_valid CHECK (change_type = ANY (ARRAY['creacion'::text, 'modificacion'::text, 'intercambio'::text, 'desactivacion'::text, 'reactivacion'::text]));
ALTER TABLE public.shift_change_logs ADD CONSTRAINT shift_change_logs_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.shift_definitions ADD CONSTRAINT shift_definitions_name_nonempty CHECK (length(TRIM(BOTH FROM COALESCE(name, ''::text))) > 0);
ALTER TABLE public.shift_definitions ADD CONSTRAINT shift_definitions_pkey PRIMARY KEY (id);
ALTER TABLE public.shift_definitions ADD CONSTRAINT shift_definitions_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.shift_definitions ADD CONSTRAINT shift_definitions_time_pair CHECK (start_time IS NULL AND end_time IS NULL OR start_time IS NOT NULL AND end_time IS NOT NULL);
ALTER TABLE public.shift_definitions ADD CONSTRAINT shift_definitions_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.suppliers ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);
ALTER TABLE public.suppliers ADD CONSTRAINT suppliers_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.suppliers ADD CONSTRAINT suppliers_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.system_config ADD CONSTRAINT system_config_pkey PRIMARY KEY (key, tenant_id);
ALTER TABLE public.system_config ADD CONSTRAINT system_config_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.tenant_branding ADD CONSTRAINT tenant_branding_company_name_length CHECK (char_length(company_name) >= 1 AND char_length(company_name) <= 200);
ALTER TABLE public.tenant_branding ADD CONSTRAINT tenant_branding_logo_url_format CHECK (logo_url = ''::text OR logo_url ~* '^https?://'::text);
ALTER TABLE public.tenant_branding ADD CONSTRAINT tenant_branding_pkey PRIMARY KEY (tenant_id);
ALTER TABLE public.tenant_branding ADD CONSTRAINT tenant_branding_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.tenant_branding ADD CONSTRAINT tenant_branding_visual_assets_object CHECK (jsonb_typeof(visual_assets) = 'object'::text);
ALTER TABLE public.tenant_memberships ADD CONSTRAINT tenant_memberships_pkey PRIMARY KEY (tenant_id, user_email);
ALTER TABLE public.tenant_memberships ADD CONSTRAINT tenant_memberships_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.tenant_role_permission_templates ADD CONSTRAINT tenant_role_permission_templates_pkey PRIMARY KEY (tenant_id, role);
ALTER TABLE public.tenant_role_permission_templates ADD CONSTRAINT tenant_role_permission_templates_role_check CHECK (role = ANY (ARRAY['company_owner'::text, 'human_resources'::text, 'admin'::text, 'manager'::text, 'prevencionista'::text, 'operador'::text, 'worker'::text]));
ALTER TABLE public.tenant_role_permission_templates ADD CONSTRAINT tenant_role_permission_templates_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.tenant_settings ADD CONSTRAINT tenant_settings_default_view_chk CHECK (default_view = ANY (ARRAY['dashboard'::text, 'calendar'::text, 'workers'::text, 'terrain'::text, 'incidents'::text, 'docs'::text, 'trainings'::text, 'shifts'::text, 'indicators'::text, 'iso'::text, 'payroll'::text, 'performance'::text, 'vacations'::text, 'finiquitos'::text, 'securitytalks'::text, 'ipermatrix'::text, 'compliancedocs'::text, 'departments'::text, 'organigrama'::text, 'eppwarehouse'::text, 'treasury'::text, 'commercial'::text, 'medicallicenses'::text, 'communications'::text, 'extendedfinance'::text, 'gdpr'::text, 'harassmentreports'::text, 'securitybreaches'::text]));
ALTER TABLE public.tenant_settings ADD CONSTRAINT tenant_settings_pkey PRIMARY KEY (tenant_id);
ALTER TABLE public.tenant_settings ADD CONSTRAINT tenant_settings_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.tenants ADD CONSTRAINT tenants_pkey PRIMARY KEY (id);
ALTER TABLE public.tenants ADD CONSTRAINT tenants_slug_key UNIQUE (slug);
ALTER TABLE public.tenants ADD CONSTRAINT tenants_status_check CHECK (status = ANY (ARRAY['pendiente'::text, 'activa'::text, 'suspendida'::text, 'cortada'::text]));
ALTER TABLE public.training_attendance ADD CONSTRAINT training_attendance_pkey PRIMARY KEY (id);
ALTER TABLE public.training_attendance ADD CONSTRAINT training_attendance_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.training_attendance ADD CONSTRAINT training_attendance_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.trainings_ds44 ADD CONSTRAINT trainings_ds44_pkey PRIMARY KEY (id);
ALTER TABLE public.trainings_ds44 ADD CONSTRAINT trainings_ds44_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.treasury_transactions ADD CONSTRAINT treasury_transactions_pkey PRIMARY KEY (id);
ALTER TABLE public.treasury_transactions ADD CONSTRAINT treasury_transactions_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.treasury_transactions ADD CONSTRAINT treasury_transactions_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.user_tenant_context ADD CONSTRAINT user_tenant_context_pkey PRIMARY KEY (user_email);
ALTER TABLE public.user_tenant_context ADD CONSTRAINT user_tenant_context_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE SET NULL;
ALTER TABLE public.vacation_balances ADD CONSTRAINT vacation_balances_pkey PRIMARY KEY (id);
ALTER TABLE public.vacation_balances ADD CONSTRAINT vacation_balances_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.vacation_balances ADD CONSTRAINT vacation_balances_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.vacation_requests ADD CONSTRAINT vacation_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.vacation_requests ADD CONSTRAINT vacation_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.vacation_requests ADD CONSTRAINT vacation_requests_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.worker_bank_accounts ADD CONSTRAINT worker_bank_accounts_pkey PRIMARY KEY (id);
ALTER TABLE public.worker_bank_accounts ADD CONSTRAINT worker_bank_accounts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.worker_bank_accounts ADD CONSTRAINT worker_bank_accounts_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.worker_discounts ADD CONSTRAINT worker_discounts_pkey PRIMARY KEY (id);
ALTER TABLE public.worker_discounts ADD CONSTRAINT worker_discounts_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.worker_discounts ADD CONSTRAINT worker_discounts_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.worker_documents ADD CONSTRAINT worker_documents_pkey PRIMARY KEY (id);
ALTER TABLE public.worker_documents ADD CONSTRAINT worker_documents_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.worker_documents ADD CONSTRAINT worker_documents_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.worker_payment_statements ADD CONSTRAINT worker_payment_statements_pkey PRIMARY KEY (id);
ALTER TABLE public.worker_payment_statements ADD CONSTRAINT worker_payment_statements_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.worker_payment_statements ADD CONSTRAINT worker_payment_statements_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.worker_requests ADD CONSTRAINT worker_requests_pkey PRIMARY KEY (id);
ALTER TABLE public.worker_requests ADD CONSTRAINT worker_requests_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.worker_requests ADD CONSTRAINT worker_requests_worker_same_tenant_fk FOREIGN KEY (tenant_id, worker_rut) REFERENCES workers(tenant_id, rut);
ALTER TABLE public.workers ADD CONSTRAINT workers_base_salary_check CHECK (base_salary >= 0::numeric);
ALTER TABLE public.workers ADD CONSTRAINT workers_department_same_tenant_fk FOREIGN KEY (tenant_id, department_id) REFERENCES departments(tenant_id, id) ON DELETE SET NULL;
ALTER TABLE public.workers ADD CONSTRAINT workers_hourly_rate_check CHECK (hourly_rate >= 0::numeric);
ALTER TABLE public.workers ADD CONSTRAINT workers_pkey PRIMARY KEY (id);
ALTER TABLE public.workers ADD CONSTRAINT workers_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE;
ALTER TABLE public.workers ADD CONSTRAINT workers_tenant_id_rut_key UNIQUE (tenant_id, rut);


-- 6. Índices independientes de constraints
CREATE INDEX attendance_rectifications_scan_event_id_idx ON public.attendance_rectifications USING btree (scan_event_id);
CREATE INDEX attendance_rectifications_tenant_id_idx ON public.attendance_rectifications USING btree (tenant_id);
CREATE INDEX daily_shifts_tenant_idx ON public.daily_shifts USING btree (tenant_id);
CREATE INDEX gps_capture_events_recent_idx ON private.gps_capture_events USING btree (user_id, recorded_at DESC);
CREATE INDEX idx_activity_logs_action_created_at ON public.activity_logs USING btree (action, created_at DESC);
CREATE INDEX idx_activity_logs_entity_created_at ON public.activity_logs USING btree (entity, created_at DESC);
CREATE INDEX idx_activity_logs_tenant ON public.activity_logs USING btree (tenant_id);
CREATE INDEX idx_activity_logs_tenant_created_at ON public.activity_logs USING btree (tenant_id, created_at DESC, id DESC);
CREATE INDEX idx_activity_logs_tenant_id_worker_rut ON public.activity_logs USING btree (tenant_id, worker_rut);
CREATE INDEX idx_allowed_emails_tenant_id ON public.allowed_emails USING btree (tenant_id);
CREATE INDEX idx_ast_logs_tenant ON public.ast_logs USING btree (tenant_id);
CREATE INDEX idx_ast_logs_tenant_id_worker_rut ON public.ast_logs USING btree (tenant_id, worker_rut);
CREATE INDEX idx_brain_graph_layout_tenant ON public.brain_graph_layout USING btree (tenant_id);
CREATE INDEX idx_brain_graph_layout_tenant_id_worker_rut ON public.brain_graph_layout USING btree (tenant_id, worker_rut);
CREATE INDEX idx_brain_graph_links_tenant ON public.brain_graph_links USING btree (tenant_id);
CREATE INDEX idx_brain_graph_links_tenant_id_worker_rut ON public.brain_graph_links USING btree (tenant_id, worker_rut);
CREATE INDEX idx_brain_graph_nodes_tenant ON public.brain_graph_nodes USING btree (tenant_id);
CREATE INDEX idx_brain_graph_nodes_tenant_id_worker_rut ON public.brain_graph_nodes USING btree (tenant_id, worker_rut);
CREATE INDEX idx_circular_acknowledgments_circular_id ON public.circular_acknowledgments USING btree (circular_id);
CREATE INDEX idx_circular_acknowledgments_tenant ON public.circular_acknowledgments USING btree (tenant_id);
CREATE INDEX idx_circular_acknowledgments_tenant_id_worker_rut ON public.circular_acknowledgments USING btree (tenant_id, worker_rut);
CREATE INDEX idx_circulars_department_id ON public.circulars USING btree (department_id);
CREATE INDEX idx_circulars_tenant ON public.circulars USING btree (tenant_id);
CREATE INDEX idx_circulars_tenant_id_worker_rut ON public.circulars USING btree (tenant_id, worker_rut);
CREATE INDEX idx_cloud_documents_tenant ON public.cloud_documents USING btree (tenant_id);
CREATE INDEX idx_cloud_documents_worker_same_tenant_fk ON public.cloud_documents USING btree (tenant_id, worker_rut);
CREATE INDEX idx_correction_requests_tenant ON public.correction_requests USING btree (tenant_id);
CREATE INDEX idx_correction_requests_tenant_id_worker_rut ON public.correction_requests USING btree (tenant_id, worker_rut);
CREATE INDEX idx_cphs_meetings_tenant ON public.cphs_meetings USING btree (tenant_id);
CREATE INDEX idx_cphs_meetings_tenant_id_worker_rut ON public.cphs_meetings USING btree (tenant_id, worker_rut);
CREATE INDEX idx_customers_tenant ON public.customers USING btree (tenant_id);
CREATE INDEX idx_customers_tenant_id_worker_rut ON public.customers USING btree (tenant_id, worker_rut);
CREATE INDEX idx_data_consent_tenant ON public.data_consent USING btree (tenant_id);
CREATE INDEX idx_data_consent_tenant_id_worker_rut ON public.data_consent USING btree (tenant_id, worker_rut);
CREATE INDEX idx_data_rights_requests_tenant ON public.data_rights_requests USING btree (tenant_id);
CREATE INDEX idx_data_rights_requests_tenant_id_worker_rut ON public.data_rights_requests USING btree (tenant_id, worker_rut);
CREATE INDEX idx_departments_tenant_id_parent_department_id ON public.departments USING btree (tenant_id, parent_department_id);
CREATE INDEX idx_epp_deliveries_tenant ON public.epp_deliveries USING btree (tenant_id);
CREATE INDEX idx_epp_deliveries_tenant_id_worker_rut ON public.epp_deliveries USING btree (tenant_id, worker_rut);
CREATE INDEX idx_epp_items_tenant ON public.epp_items USING btree (tenant_id);
CREATE INDEX idx_epp_logs_tenant ON public.epp_logs USING btree (tenant_id);
CREATE INDEX idx_epp_logs_tenant_id_worker_rut ON public.epp_logs USING btree (tenant_id, worker_rut);
CREATE INDEX idx_epp_returns_tenant ON public.epp_returns USING btree (tenant_id);
CREATE INDEX idx_epp_returns_tenant_id_worker_rut ON public.epp_returns USING btree (tenant_id, worker_rut);
CREATE INDEX idx_epp_stock_tenant ON public.epp_stock USING btree (tenant_id);
CREATE INDEX idx_external_services_tenant ON public.external_services USING btree (tenant_id);
CREATE INDEX idx_finiquito_records_tenant ON public.finiquito_records USING btree (tenant_id);
CREATE INDEX idx_finiquito_records_tenant_id_worker_rut ON public.finiquito_records USING btree (tenant_id, worker_rut);
CREATE INDEX idx_harassment_reports_tenant ON public.harassment_reports USING btree (tenant_id);
CREATE INDEX idx_harassment_reports_tenant_id_worker_rut ON public.harassment_reports USING btree (tenant_id, worker_rut);
CREATE INDEX idx_hhc_plan_tenant ON public.hhc_plan USING btree (tenant_id);
CREATE INDEX idx_hhc_plan_tenant_id_worker_rut ON public.hhc_plan USING btree (tenant_id, worker_rut);
CREATE INDEX idx_honeytokens_tenant ON public.honeytokens USING btree (tenant_id);
CREATE INDEX idx_honeytokens_tenant_id_worker_rut ON public.honeytokens USING btree (tenant_id, worker_rut);
CREATE INDEX idx_incidents_ds44_tenant_id_worker_rut ON public.incidents_ds44 USING btree (tenant_id, worker_rut);
CREATE INDEX idx_internal_loans_tenant ON public.internal_loans USING btree (tenant_id);
CREATE INDEX idx_internal_loans_tenant_id_worker_rut ON public.internal_loans USING btree (tenant_id, worker_rut);
CREATE INDEX idx_invoice_items_invoice_id ON public.invoice_items USING btree (invoice_id);
CREATE INDEX idx_invoice_items_tenant ON public.invoice_items USING btree (tenant_id);
CREATE INDEX idx_invoice_items_tenant_id_worker_rut ON public.invoice_items USING btree (tenant_id, worker_rut);
CREATE INDEX idx_invoices_customer_id ON public.invoices USING btree (customer_id);
CREATE INDEX idx_invoices_quote_id ON public.invoices USING btree (quote_id);
CREATE INDEX idx_invoices_tenant ON public.invoices USING btree (tenant_id);
CREATE INDEX idx_invoices_tenant_id_worker_rut ON public.invoices USING btree (tenant_id, worker_rut);
CREATE INDEX idx_iper_entries_tenant ON public.iper_entries USING btree (tenant_id);
CREATE INDEX idx_iper_entries_tenant_id_worker_rut ON public.iper_entries USING btree (tenant_id, worker_rut);
CREATE INDEX idx_iso_audits_tenant ON public.iso_audits USING btree (tenant_id);
CREATE INDEX idx_iso_audits_tenant_id_worker_rut ON public.iso_audits USING btree (tenant_id, worker_rut);
CREATE INDEX idx_login_attempts_tenant_id ON public.login_attempts USING btree (tenant_id);
CREATE INDEX idx_medical_licenses_tenant ON public.medical_licenses USING btree (tenant_id);
CREATE INDEX idx_medical_licenses_tenant_id_worker_rut ON public.medical_licenses USING btree (tenant_id, worker_rut);
CREATE INDEX idx_payroll_items_tenant ON public.payroll_items USING btree (tenant_id);
CREATE INDEX idx_payroll_items_tenant_id_period_id ON public.payroll_items USING btree (tenant_id, period_id);
CREATE INDEX idx_payroll_items_tenant_id_worker_rut ON public.payroll_items USING btree (tenant_id, worker_rut);
CREATE INDEX idx_payroll_periods_tenant ON public.payroll_periods USING btree (tenant_id);
CREATE INDEX idx_payroll_periods_tenant_id_worker_rut ON public.payroll_periods USING btree (tenant_id, worker_rut);
CREATE INDEX idx_performance_evaluations_tenant ON public.performance_evaluations USING btree (tenant_id);
CREATE INDEX idx_performance_evaluations_tenant_id_worker_rut ON public.performance_evaluations USING btree (tenant_id, worker_rut);
CREATE INDEX idx_performance_feedback_tenant ON public.performance_feedback USING btree (tenant_id);
CREATE INDEX idx_performance_feedback_tenant_id_worker_rut ON public.performance_feedback USING btree (tenant_id, worker_rut);
CREATE INDEX idx_performance_objectives_tenant ON public.performance_objectives USING btree (tenant_id);
CREATE INDEX idx_performance_objectives_tenant_id_worker_rut ON public.performance_objectives USING btree (tenant_id, worker_rut);
CREATE INDEX idx_purchase_order_items_purchase_order_id ON public.purchase_order_items USING btree (purchase_order_id);
CREATE INDEX idx_purchase_order_items_tenant ON public.purchase_order_items USING btree (tenant_id);
CREATE INDEX idx_purchase_order_items_tenant_id_worker_rut ON public.purchase_order_items USING btree (tenant_id, worker_rut);
CREATE INDEX idx_purchase_orders_supplier_id ON public.purchase_orders USING btree (supplier_id);
CREATE INDEX idx_purchase_orders_tenant ON public.purchase_orders USING btree (tenant_id);
CREATE INDEX idx_purchase_orders_tenant_id_worker_rut ON public.purchase_orders USING btree (tenant_id, worker_rut);
CREATE INDEX idx_qr_scan_events_tenant ON public.qr_scan_events USING btree (tenant_id);
CREATE INDEX idx_qr_scan_events_worker_date ON public.qr_scan_events USING btree (tenant_id, worker_rut, scan_date DESC);
CREATE INDEX idx_quote_items_quote_id ON public.quote_items USING btree (quote_id);
CREATE INDEX idx_quote_items_tenant ON public.quote_items USING btree (tenant_id);
CREATE INDEX idx_quote_items_tenant_id_worker_rut ON public.quote_items USING btree (tenant_id, worker_rut);
CREATE INDEX idx_quotes_tenant ON public.quotes USING btree (tenant_id);
CREATE INDEX idx_quotes_tenant_id_worker_rut ON public.quotes USING btree (tenant_id, worker_rut);
CREATE INDEX idx_saas_billing_notices_account_id ON public.saas_billing_notices USING btree (account_id);
CREATE INDEX idx_saas_billing_notices_status_due ON public.saas_billing_notices USING btree (status, due_date);
CREATE INDEX idx_saas_billing_notices_tenant_due ON public.saas_billing_notices USING btree (tenant_id, due_date DESC);
CREATE INDEX idx_saas_customer_notifications_tenant_created ON public.saas_customer_notifications USING btree (tenant_id, created_at DESC);
CREATE INDEX idx_saas_data_assets_created_by ON public.saas_data_assets USING btree (created_by);
CREATE INDEX idx_saas_data_assets_retention ON public.saas_data_assets USING btree (tenant_id, retention_days, legal_hold);
CREATE INDEX idx_saas_data_assets_tenant_status ON public.saas_data_assets USING btree (tenant_id, status, sensitivity_level);
CREATE INDEX idx_saas_data_assets_updated_by ON public.saas_data_assets USING btree (updated_by);
CREATE INDEX idx_saas_data_audit_events_actor_user_id ON public.saas_data_audit_events USING btree (actor_user_id);
CREATE INDEX idx_saas_data_audit_tenant_created ON public.saas_data_audit_events USING btree (tenant_id, created_at DESC);
CREATE INDEX idx_saas_data_governance_profiles_created_by ON public.saas_data_governance_profiles USING btree (created_by);
CREATE INDEX idx_saas_data_governance_profiles_updated_by ON public.saas_data_governance_profiles USING btree (updated_by);
CREATE INDEX idx_saas_data_incidents_asset_id ON public.saas_data_incidents USING btree (asset_id);
CREATE INDEX idx_saas_data_incidents_created_by ON public.saas_data_incidents USING btree (created_by);
CREATE INDEX idx_saas_data_incidents_tenant_status ON public.saas_data_incidents USING btree (tenant_id, status, severity, detected_at DESC);
CREATE INDEX idx_saas_data_incidents_updated_by ON public.saas_data_incidents USING btree (updated_by);
CREATE INDEX idx_saas_data_requests_approved_by ON public.saas_data_requests USING btree (approved_by);
CREATE INDEX idx_saas_data_requests_asset_id ON public.saas_data_requests USING btree (asset_id);
CREATE INDEX idx_saas_data_requests_created_by ON public.saas_data_requests USING btree (created_by);
CREATE INDEX idx_saas_data_requests_tenant_status ON public.saas_data_requests USING btree (tenant_id, status, created_at DESC);
CREATE INDEX idx_saas_data_requests_updated_by ON public.saas_data_requests USING btree (updated_by);
CREATE INDEX idx_saas_demo_operators_demo_tenant_id ON public.saas_demo_operators USING btree (demo_tenant_id);
CREATE INDEX idx_saas_ip_access_rules_created_by ON public.saas_ip_access_rules USING btree (created_by);
CREATE INDEX idx_saas_ip_access_rules_network ON public.saas_ip_access_rules USING gist (network inet_ops);
CREATE INDEX idx_saas_ip_access_rules_scope ON public.saas_ip_access_rules USING btree (tenant_id, active, mode, priority);
CREATE INDEX idx_saas_ip_access_rules_updated_by ON public.saas_ip_access_rules USING btree (updated_by);
CREATE INDEX idx_saas_notifications_tenant_created ON public.saas_customer_notifications USING btree (tenant_id, created_at DESC);
CREATE INDEX idx_saas_notifications_tenant_priority ON public.saas_customer_notifications USING btree (tenant_id, priority, created_at DESC);
CREATE INDEX idx_saas_notifications_tenant_unread ON public.saas_customer_notifications USING btree (tenant_id, created_at DESC) WHERE (read_at IS NULL);
CREATE INDEX idx_saas_onboarding_deliveries_status ON public.saas_onboarding_deliveries USING btree (status, created_at DESC);
CREATE INDEX idx_saas_onboarding_deliveries_tenant_created ON public.saas_onboarding_deliveries USING btree (tenant_id, created_at DESC);
CREATE INDEX idx_saas_tenant_contacts_created_by ON public.saas_tenant_contacts USING btree (created_by);
CREATE INDEX idx_saas_tenant_contacts_tenant_status ON public.saas_tenant_contacts USING btree (tenant_id, status, contact_type);
CREATE INDEX idx_saas_tenant_contacts_updated_by ON public.saas_tenant_contacts USING btree (updated_by);
CREATE INDEX idx_saas_tenant_contracts_tenant_status ON public.saas_tenant_contracts USING btree (tenant_id, status, expires_at);
CREATE INDEX idx_saas_tenant_subscriptions_plan_id ON public.saas_tenant_subscriptions USING btree (plan_id);
CREATE INDEX idx_saas_usage_daily_tenant_date ON public.saas_tenant_usage_daily USING btree (tenant_id, usage_date DESC);
CREATE INDEX idx_salary_advances_tenant ON public.salary_advances USING btree (tenant_id);
CREATE INDEX idx_salary_advances_tenant_id_worker_rut ON public.salary_advances USING btree (tenant_id, worker_rut);
CREATE INDEX idx_security_alerts_tenant ON public.security_alerts USING btree (tenant_id);
CREATE INDEX idx_security_alerts_tenant_id_worker_rut ON public.security_alerts USING btree (tenant_id, worker_rut);
CREATE INDEX idx_security_breach_reports_tenant ON public.security_breach_reports USING btree (tenant_id);
CREATE INDEX idx_security_breach_reports_tenant_id_worker_rut ON public.security_breach_reports USING btree (tenant_id, worker_rut);
CREATE INDEX idx_security_talks_tenant ON public.security_talks USING btree (tenant_id);
CREATE INDEX idx_security_talks_tenant_id_worker_rut ON public.security_talks USING btree (tenant_id, worker_rut);
CREATE INDEX idx_shift_assignments_tenant ON public.shift_assignments USING btree (tenant_id);
CREATE INDEX idx_shift_assignments_tenant_dates ON public.shift_assignments USING btree (tenant_id, start_date, end_date) WHERE active;
CREATE INDEX idx_shift_assignments_tenant_id_shift_definition_id ON public.shift_assignments USING btree (tenant_id, shift_definition_id);
CREATE INDEX idx_shift_assignments_tenant_worker_active ON public.shift_assignments USING btree (tenant_id, worker_rut, active);
CREATE INDEX idx_shift_change_logs_tenant ON public.shift_change_logs USING btree (tenant_id);
CREATE INDEX idx_shift_change_logs_tenant_worker_created ON public.shift_change_logs USING btree (tenant_id, worker_rut, created_at DESC);
CREATE INDEX idx_shift_definitions_tenant ON public.shift_definitions USING btree (tenant_id);
CREATE INDEX idx_shift_definitions_tenant_active ON public.shift_definitions USING btree (tenant_id, active);
CREATE INDEX idx_shift_definitions_tenant_id_worker_rut ON public.shift_definitions USING btree (tenant_id, worker_rut);
CREATE INDEX idx_suppliers_tenant ON public.suppliers USING btree (tenant_id);
CREATE INDEX idx_suppliers_tenant_id_worker_rut ON public.suppliers USING btree (tenant_id, worker_rut);
CREATE INDEX idx_system_config_tenant_id ON public.system_config USING btree (tenant_id);
CREATE INDEX idx_training_attendance_tenant ON public.training_attendance USING btree (tenant_id);
CREATE INDEX idx_training_attendance_tenant_id_worker_rut ON public.training_attendance USING btree (tenant_id, worker_rut);
CREATE INDEX idx_treasury_transactions_tenant ON public.treasury_transactions USING btree (tenant_id);
CREATE INDEX idx_treasury_transactions_tenant_id_worker_rut ON public.treasury_transactions USING btree (tenant_id, worker_rut);
CREATE INDEX idx_user_tenant_context_tenant_id ON public.user_tenant_context USING btree (tenant_id);
CREATE INDEX idx_vacation_balances_tenant ON public.vacation_balances USING btree (tenant_id);
CREATE INDEX idx_vacation_balances_tenant_id_worker_rut ON public.vacation_balances USING btree (tenant_id, worker_rut);
CREATE INDEX idx_vacation_requests_tenant ON public.vacation_requests USING btree (tenant_id);
CREATE INDEX idx_vacation_requests_tenant_id_worker_rut ON public.vacation_requests USING btree (tenant_id, worker_rut);
CREATE INDEX idx_worker_bank_accounts_tenant ON public.worker_bank_accounts USING btree (tenant_id);
CREATE INDEX idx_worker_bank_accounts_tenant_id_worker_rut ON public.worker_bank_accounts USING btree (tenant_id, worker_rut);
CREATE INDEX idx_worker_discounts_tenant ON public.worker_discounts USING btree (tenant_id);
CREATE INDEX idx_worker_discounts_tenant_id_worker_rut ON public.worker_discounts USING btree (tenant_id, worker_rut);
CREATE INDEX idx_worker_documents_tenant ON public.worker_documents USING btree (tenant_id);
CREATE INDEX idx_worker_documents_tenant_id_worker_rut ON public.worker_documents USING btree (tenant_id, worker_rut);
CREATE INDEX idx_worker_payment_statements_tenant ON public.worker_payment_statements USING btree (tenant_id);
CREATE INDEX idx_worker_payment_statements_tenant_id_worker_rut ON public.worker_payment_statements USING btree (tenant_id, worker_rut);
CREATE INDEX idx_worker_requests_tenant ON public.worker_requests USING btree (tenant_id);
CREATE INDEX idx_worker_requests_tenant_id_worker_rut ON public.worker_requests USING btree (tenant_id, worker_rut);
CREATE INDEX idx_workers_tenant_id_department_id ON public.workers USING btree (tenant_id, department_id);
CREATE INDEX incidents_tenant_idx ON public.incidents_ds44 USING btree (tenant_id);
CREATE INDEX login_attempts_identifier_created_idx ON public.login_attempts USING btree (identifier, created_at);
CREATE INDEX qr_scan_events_capture_dedupe_lookup_idx ON public.qr_scan_events USING btree (tenant_id, regexp_replace(upper(worker_rut), '[.[:space:]-]'::text, ''::text, 'g'::text), COALESCE(captured_scan_date, scan_date), scan_type) WHERE (validated = true);
CREATE INDEX saas_public_landing_settings_updated_by_idx ON public.saas_public_landing_settings USING btree (updated_by);
CREATE INDEX trainings_tenant_idx ON public.trainings_ds44 USING btree (tenant_id);
CREATE INDEX workers_tenant_idx ON public.workers USING btree (tenant_id);
CREATE UNIQUE INDEX brain_graph_layout_node_tenant_uidx ON public.brain_graph_layout USING btree (node_id, tenant_id);
CREATE UNIQUE INDEX qr_scan_events_idempotency_key_uq ON public.qr_scan_events USING btree (tenant_id, idempotency_key) WHERE (idempotency_key IS NOT NULL);
CREATE UNIQUE INDEX qr_scan_events_receipt_code_key ON public.qr_scan_events USING btree (receipt_code);
CREATE UNIQUE INDEX qr_scan_events_tenant_chain_sequence_uq ON public.qr_scan_events USING btree (tenant_id, chain_sequence) WHERE ((row_hash IS NOT NULL) AND (chain_sequence IS NOT NULL));
CREATE UNIQUE INDEX uq_circular_acknowledgments_tenant_circular_worker ON public.circular_acknowledgments USING btree (tenant_id, circular_id, worker_rut);
CREATE UNIQUE INDEX uq_shift_assignments_active_worker ON public.shift_assignments USING btree (tenant_id, worker_rut) WHERE active;
CREATE UNIQUE INDEX uq_worker_bank_accounts_tenant_worker_account ON public.worker_bank_accounts USING btree (tenant_id, worker_rut, account_number);


-- 7. Row Level Security tal como está habilitado en origen
ALTER TABLE private.gps_capture_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.gps_session_attestations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.allowed_emails ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ast_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_rectifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_time_sync ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brain_graph_layout ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brain_graph_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brain_graph_nodes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circular_acknowledgments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circulars ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cloud_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.correction_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cphs_meetings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_consent ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_rights_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.epp_deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.epp_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.epp_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.epp_returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.epp_stock ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.external_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.finiquito_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.harassment_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hhc_plan ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.honeytokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incidents_ds44 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.internal_loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.iper_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.iso_audits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.login_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medical_licenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payroll_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payroll_periods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performance_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performance_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performance_objectives ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.public_landing_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qr_scan_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_billing_notices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_customer_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_customer_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_data_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_data_audit_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_data_governance_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_data_incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_data_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_demo_operators ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_ip_access_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_onboarding_deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_onboarding_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_public_landing_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_contracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_deployments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_feature_overrides ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saas_tenant_usage_daily ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.salary_advances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_breach_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_talks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shift_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shift_change_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shift_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_branding ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_role_permission_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.training_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trainings_ds44 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treasury_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_tenant_context ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vacation_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vacation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_bank_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_discounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_payment_statements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workers ENABLE ROW LEVEL SECURITY;


-- 8. Triggers de public/private
CREATE TRIGGER attendance_daily_shift_validate BEFORE INSERT OR UPDATE ON daily_shifts FOR EACH ROW EXECUTE FUNCTION private.validate_daily_shift_write();
CREATE TRIGGER attendance_qr_insert_validate BEFORE INSERT ON qr_scan_events FOR EACH ROW EXECUTE FUNCTION private.validate_qr_attendance_insert();
CREATE TRIGGER attendance_rectifications_check_scan_event BEFORE INSERT OR UPDATE ON attendance_rectifications FOR EACH ROW EXECUTE FUNCTION private.validate_attendance_rectification_scan_event();
CREATE TRIGGER attendance_rectifications_no_delete BEFORE DELETE ON attendance_rectifications FOR EACH ROW EXECUTE FUNCTION private.block_delete();
CREATE TRIGGER attendance_rectifications_seal BEFORE INSERT OR UPDATE ON attendance_rectifications FOR EACH ROW EXECUTE FUNCTION private.rectification_seal();
CREATE TRIGGER attendance_reports_no_delete BEFORE DELETE ON attendance_reports FOR EACH ROW EXECUTE FUNCTION private.block_delete();
CREATE TRIGGER protect_business_security_fields BEFORE UPDATE ON allowed_emails FOR EACH ROW EXECUTE FUNCTION protect_business_security_fields();
CREATE TRIGGER protect_saas_notification_content BEFORE UPDATE ON saas_customer_notifications FOR EACH ROW EXECUTE FUNCTION protect_saas_notification_content();
CREATE TRIGGER qr_scan_events_seal BEFORE INSERT ON qr_scan_events FOR EACH ROW EXECUTE FUNCTION private.qr_scan_events_seal();
CREATE TRIGGER saas_data_assets_updated_at BEFORE UPDATE ON saas_data_assets FOR EACH ROW EXECUTE FUNCTION touch_saas_governance_updated_at();
CREATE TRIGGER saas_data_governance_profiles_updated_at BEFORE UPDATE ON saas_data_governance_profiles FOR EACH ROW EXECUTE FUNCTION touch_saas_governance_updated_at();
CREATE TRIGGER saas_data_incidents_updated_at BEFORE UPDATE ON saas_data_incidents FOR EACH ROW EXECUTE FUNCTION touch_saas_governance_updated_at();
CREATE TRIGGER saas_data_requests_updated_at BEFORE UPDATE ON saas_data_requests FOR EACH ROW EXECUTE FUNCTION touch_saas_governance_updated_at();
CREATE TRIGGER saas_ip_access_rules_updated_at BEFORE UPDATE ON saas_ip_access_rules FOR EACH ROW EXECUTE FUNCTION touch_saas_ip_access_rule_updated_at();
CREATE TRIGGER saas_tenant_contacts_updated_at BEFORE UPDATE ON saas_tenant_contacts FOR EACH ROW EXECUTE FUNCTION touch_saas_governance_updated_at();
CREATE TRIGGER trg_saas_billing_notices_updated_at BEFORE UPDATE ON saas_billing_notices FOR EACH ROW EXECUTE FUNCTION touch_saas_billing_notice_updated_at();
CREATE TRIGGER trg_saas_onboarding_profiles_updated_at BEFORE UPDATE ON saas_onboarding_profiles FOR EACH ROW EXECUTE FUNCTION touch_saas_onboarding_profile_updated_at();
CREATE TRIGGER trg_saas_tenant_contracts_updated_at BEFORE UPDATE ON saas_tenant_contracts FOR EACH ROW EXECUTE FUNCTION touch_saas_tenant_contract_updated_at();


-- 9. Policies de public/private
CREATE POLICY "read attendance reports" ON public.attendance_reports AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) AND (is_admin() OR (current_user_role() = ANY (ARRAY['company_owner'::text, 'human_resources'::text])) OR (regexp_replace(upper(worker_rut), '[.[:space:]-]'::text, ''::text, 'g'::text) = regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text)))));
CREATE POLICY "staff manage rectifications" ON public.attendance_rectifications AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) AND (is_admin() OR (current_user_role() = ANY (ARRAY['company_owner'::text, 'human_resources'::text])) OR (regexp_replace(upper(worker_rut), '[.[:space:]-]'::text, ''::text, 'g'::text) = regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text)))));
CREATE POLICY "staff propose rectifications" ON public.attendance_rectifications AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((tenant_id = current_tenant_id()) AND (status = 'pendiente'::text) AND (is_admin() OR (current_user_role() = ANY (ARRAY['company_owner'::text, 'human_resources'::text])))));
CREATE POLICY "staff read time sync" ON public.attendance_time_sync AS PERMISSIVE FOR SELECT TO authenticated USING (is_admin());
CREATE POLICY allowed_owner ON public.allowed_emails AS PERMISSIVE FOR ALL TO authenticated USING ((is_platform_owner() OR (lower(email) = current_user_email()))) WITH CHECK ((is_platform_owner() OR (lower(email) = current_user_email())));
CREATE POLICY anon_read_public_branding ON public.system_config AS PERMISSIVE FOR SELECT TO anon USING ((key = ANY (ARRAY['company_name'::text, 'company_logo_url'::text, 'color_theme'::text, 'glass_opacity'::text, 'session_timeout_minutes'::text])));
CREATE POLICY attendance_daily_shifts_delete_authorized ON public.daily_shifts AS RESTRICTIVE FOR DELETE TO authenticated USING ((attendance_actor_can_delete() AND (tenant_id = current_tenant_id())));
CREATE POLICY attendance_daily_shifts_insert_authorized ON public.daily_shifts AS RESTRICTIVE FOR INSERT TO authenticated WITH CHECK ((attendance_actor_can_write() AND (tenant_id = current_tenant_id())));
CREATE POLICY attendance_daily_shifts_update_authorized ON public.daily_shifts AS RESTRICTIVE FOR UPDATE TO authenticated USING ((attendance_actor_can_write() AND (tenant_id = current_tenant_id()))) WITH CHECK ((attendance_actor_can_write() AND (tenant_id = current_tenant_id())));
CREATE POLICY attendance_qr_insert_authorized ON public.qr_scan_events AS RESTRICTIVE FOR INSERT TO authenticated WITH CHECK ((attendance_actor_can_write() AND (tenant_id = current_tenant_id())));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.activity_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.allowed_emails AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.brain_graph_layout AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.circular_acknowledgments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.circulars AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.cloud_documents AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.correction_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.customers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.daily_shifts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.departments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.epp_deliveries AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.epp_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.epp_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.epp_returns AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.epp_stock AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.finiquito_records AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.harassment_reports AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.incidents_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.internal_loans AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.invoice_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.invoices AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.iper_entries AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.medical_licenses AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.payroll_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.payroll_periods AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.performance_evaluations AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.performance_feedback AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.performance_objectives AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.purchase_order_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.purchase_orders AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.quote_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.quotes AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.saas_demo_operators AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.saas_plans AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.saas_tenant_feature_overrides AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.salary_advances AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.security_alerts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.security_breach_reports AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.security_talks AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.shift_assignments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.shift_change_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.shift_definitions AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.suppliers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.tenant_settings AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.tenants AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.training_attendance AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.trainings_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.treasury_transactions AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.vacation_balances AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.vacation_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.worker_bank_accounts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.worker_discounts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.worker_documents AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.worker_payment_statements AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY bjsigapp_mfa_aal2_required ON public.workers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (( SELECT auth.jwt() AS jwt) ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY block_anonymous_sessions ON public.activity_logs AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.allowed_emails AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.ast_logs AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.attendance_rectifications AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.attendance_reports AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.attendance_time_sync AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.brain_graph_layout AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.brain_graph_links AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.brain_graph_nodes AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.circular_acknowledgments AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.circulars AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.cloud_documents AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.correction_requests AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.cphs_meetings AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.customers AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.daily_shifts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.data_consent AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.data_rights_requests AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.departments AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.epp_deliveries AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.epp_items AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.epp_logs AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.epp_returns AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.epp_stock AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.external_services AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.finiquito_records AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.harassment_reports AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.hhc_plan AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.honeytokens AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.incidents_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.internal_loans AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.invoice_items AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.invoices AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.iper_entries AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.iso_audits AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.login_attempts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.medical_licenses AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.payroll_items AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.payroll_periods AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.performance_evaluations AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.performance_feedback AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.performance_objectives AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.purchase_order_items AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.purchase_orders AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.qr_scan_events AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.quote_items AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.quotes AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_billing_notices AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_customer_accounts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_customer_notifications AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_data_assets AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_data_audit_events AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_data_governance_profiles AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_data_incidents AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_data_requests AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_demo_operators AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_ip_access_rules AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_onboarding_deliveries AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_onboarding_profiles AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_plans AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_contacts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_contracts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_deployments AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_feature_overrides AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_subscriptions AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.saas_tenant_usage_daily AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.salary_advances AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.security_alerts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.security_breach_reports AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.security_talks AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.shift_assignments AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.shift_change_logs AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.shift_definitions AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.suppliers AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.system_config AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.tenant_branding AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.tenant_memberships AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.tenant_role_permission_templates AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.tenant_settings AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.tenants AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.training_attendance AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.trainings_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.treasury_transactions AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.user_tenant_context AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.vacation_balances AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.vacation_requests AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.worker_bank_accounts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.worker_discounts AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.worker_documents AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.worker_payment_statements AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.worker_requests AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY block_anonymous_sessions ON public.workers AS RESTRICTIVE FOR ALL TO authenticated USING ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE)) WITH CHECK ((COALESCE(((( SELECT auth.jwt() AS jwt) ->> 'is_anonymous'::text))::boolean, false) IS NOT TRUE));
CREATE POLICY branding_platform_delete ON public.tenant_branding AS PERMISSIVE FOR DELETE TO authenticated USING (is_platform_owner());
CREATE POLICY branding_platform_insert ON public.tenant_branding AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (is_platform_owner());
CREATE POLICY branding_platform_update ON public.tenant_branding AS PERMISSIVE FOR UPDATE TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY branding_tenant_select ON public.tenant_branding AS PERMISSIVE FOR SELECT TO authenticated USING ((is_platform_owner() OR (tenant_id = current_tenant_id())));
CREATE POLICY context_self ON public.user_tenant_context AS PERMISSIVE FOR ALL TO authenticated USING ((lower(user_email) = current_user_email())) WITH CHECK ((lower(user_email) = current_user_email()));
CREATE POLICY customer_accounts_owner ON public.saas_customer_accounts AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY demo_operators_owner ON public.saas_demo_operators AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY deny_all_login_attempts_delete ON public.login_attempts AS PERMISSIVE FOR DELETE TO anon, authenticated USING (false);
CREATE POLICY deny_all_login_attempts_insert ON public.login_attempts AS PERMISSIVE FOR INSERT TO anon, authenticated WITH CHECK (false);
CREATE POLICY deny_all_login_attempts_select ON public.login_attempts AS PERMISSIVE FOR SELECT TO anon, authenticated USING (false);
CREATE POLICY deny_all_login_attempts_update ON public.login_attempts AS PERMISSIVE FOR UPDATE TO anon, authenticated USING (false) WITH CHECK (false);
CREATE POLICY deployment_owner ON public.saas_tenant_deployments AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY feature_overrides_owner ON public.saas_tenant_feature_overrides AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY gps_session_required ON public.activity_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.allowed_emails AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.ast_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.brain_graph_layout AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.brain_graph_links AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.brain_graph_nodes AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.circular_acknowledgments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.circulars AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.cloud_documents AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.correction_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.cphs_meetings AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.customers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.daily_shifts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.data_consent AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.data_rights_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.departments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.epp_deliveries AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.epp_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.epp_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.epp_returns AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.epp_stock AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.external_services AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.finiquito_records AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.harassment_reports AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.hhc_plan AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.honeytokens AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.incidents_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.internal_loans AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.invoice_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.invoices AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.iper_entries AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.iso_audits AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.login_attempts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.medical_licenses AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.payroll_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.payroll_periods AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.performance_evaluations AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.performance_feedback AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.performance_objectives AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.purchase_order_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.purchase_orders AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.qr_scan_events AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.quote_items AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.quotes AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_billing_notices AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_customer_accounts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_customer_notifications AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_data_assets AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_data_audit_events AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_data_governance_profiles AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_data_incidents AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_data_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_demo_operators AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_ip_access_rules AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_onboarding_deliveries AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_onboarding_profiles AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_plans AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_contacts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_contracts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_deployments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_feature_overrides AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_subscriptions AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.saas_tenant_usage_daily AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.salary_advances AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.security_alerts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.security_breach_reports AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.security_talks AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.shift_assignments AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.shift_change_logs AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.shift_definitions AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.suppliers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.system_config AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.tenant_branding AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.tenant_memberships AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.tenant_role_permission_templates AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.tenant_settings AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.tenants AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.training_attendance AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.trainings_ds44 AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.treasury_transactions AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.user_tenant_context AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.vacation_balances AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.vacation_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.worker_bank_accounts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.worker_discounts AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.worker_documents AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.worker_payment_statements AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.worker_requests AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY gps_session_required ON public.workers AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY iteration4_shift_assignment_worker_read ON public.shift_assignments AS RESTRICTIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) AND ((COALESCE(current_user_role(), 'guest'::text) <> 'worker'::text) OR (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text)))));
CREATE POLICY membership_owner_write ON public.tenant_memberships AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY membership_self ON public.tenant_memberships AS PERMISSIVE FOR SELECT TO authenticated USING ((is_platform_owner() OR (lower(user_email) = current_user_email())));
CREATE POLICY op_departments ON public.departments AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY op_incidents ON public.incidents_ds44 AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY op_shifts ON public.daily_shifts AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY op_trainings ON public.trainings_ds44 AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY op_workers ON public.workers AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY saas_billing_notices_platform_owner ON public.saas_billing_notices AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_data_assets_platform_owner ON public.saas_data_assets AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_data_audit_events_platform_owner ON public.saas_data_audit_events AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_data_governance_profiles_platform_owner ON public.saas_data_governance_profiles AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_data_incidents_platform_owner ON public.saas_data_incidents AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_data_requests_platform_owner ON public.saas_data_requests AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_ip_access_rules_platform_owner ON public.saas_ip_access_rules AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_notifications_tenant_select ON public.saas_customer_notifications AS PERMISSIVE FOR SELECT TO authenticated USING ((is_platform_owner() OR (tenant_id = current_tenant_id())));
CREATE POLICY saas_onboarding_deliveries_platform_owner ON public.saas_onboarding_deliveries AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_onboarding_profiles_platform_owner ON public.saas_onboarding_profiles AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_overrides_owner_all ON public.saas_tenant_feature_overrides AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_plans_owner ON public.saas_plans AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_plans_owner_all ON public.saas_plans AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_platform_owner_activity_logs_select ON public.activity_logs AS PERMISSIVE FOR SELECT TO authenticated USING (is_platform_owner());
CREATE POLICY saas_platform_owner_feature_overrides_all ON public.saas_tenant_feature_overrides AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_platform_owner_workers_select ON public.workers AS PERMISSIVE FOR SELECT TO authenticated USING (is_platform_owner());
CREATE POLICY saas_subscriptions_owner_all ON public.saas_tenant_subscriptions AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_tenant_contacts_platform_owner ON public.saas_tenant_contacts AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_tenant_contracts_platform_owner ON public.saas_tenant_contracts AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY saas_tenant_usage_daily_platform_owner ON public.saas_tenant_usage_daily AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY select_epp_deliveries_tenant ON public.epp_deliveries AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) OR is_superadmin()));
CREATE POLICY select_epp_items_tenant ON public.epp_items AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) OR is_superadmin()));
CREATE POLICY select_epp_returns_tenant ON public.epp_returns AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) OR is_superadmin()));
CREATE POLICY select_epp_stock_tenant ON public.epp_stock AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) OR is_superadmin()));
CREATE POLICY shift_assignments_tenant_delete ON public.shift_assignments AS PERMISSIVE FOR DELETE TO authenticated USING (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY shift_assignments_tenant_insert ON public.shift_assignments AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY shift_assignments_tenant_select ON public.shift_assignments AS PERMISSIVE FOR SELECT TO authenticated USING ((tenant_id = current_tenant_id()));
CREATE POLICY shift_assignments_tenant_update ON public.shift_assignments AS PERMISSIVE FOR UPDATE TO authenticated USING (((tenant_id = current_tenant_id()) AND shift_actor_can_write())) WITH CHECK (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY shift_change_logs_tenant_select ON public.shift_change_logs AS PERMISSIVE FOR SELECT TO authenticated USING ((tenant_id = current_tenant_id()));
CREATE POLICY shift_definitions_tenant_delete ON public.shift_definitions AS PERMISSIVE FOR DELETE TO authenticated USING (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY shift_definitions_tenant_insert ON public.shift_definitions AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY shift_definitions_tenant_select ON public.shift_definitions AS PERMISSIVE FOR SELECT TO authenticated USING ((tenant_id = current_tenant_id()));
CREATE POLICY shift_definitions_tenant_update ON public.shift_definitions AS PERMISSIVE FOR UPDATE TO authenticated USING (((tenant_id = current_tenant_id()) AND shift_actor_can_write())) WITH CHECK (((tenant_id = current_tenant_id()) AND shift_actor_can_write()));
CREATE POLICY subscription_owner ON public.saas_tenant_subscriptions AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY system_config_boundary ON public.system_config AS PERMISSIVE FOR ALL TO authenticated USING ((is_platform_owner() OR (tenant_id = current_tenant_id()))) WITH CHECK ((is_platform_owner() OR (tenant_id = current_tenant_id())));
CREATE POLICY tenant_boundary_activity_logs ON public.activity_logs AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_ast_logs ON public.ast_logs AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_brain_graph_layout ON public.brain_graph_layout AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_brain_graph_links ON public.brain_graph_links AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_brain_graph_nodes ON public.brain_graph_nodes AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_circular_acknowledgments ON public.circular_acknowledgments AS PERMISSIVE FOR ALL TO authenticated USING (((tenant_id = current_tenant_id()) AND ((COALESCE(current_user_role(), 'guest'::text) <> 'worker'::text) OR (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))))) WITH CHECK (((tenant_id = current_tenant_id()) AND ((COALESCE(current_user_role(), 'guest'::text) <> 'worker'::text) OR (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text)))));
CREATE POLICY tenant_boundary_circulars ON public.circulars AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_cloud_documents ON public.cloud_documents AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_correction_requests ON public.correction_requests AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_cphs_meetings ON public.cphs_meetings AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_customers ON public.customers AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_data_consent ON public.data_consent AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_data_rights_requests ON public.data_rights_requests AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_epp_deliveries ON public.epp_deliveries AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_epp_items ON public.epp_items AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_epp_logs ON public.epp_logs AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_epp_returns ON public.epp_returns AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_epp_stock ON public.epp_stock AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_external_services ON public.external_services AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_finiquito_records ON public.finiquito_records AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_harassment_reports ON public.harassment_reports AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_hhc_plan ON public.hhc_plan AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_honeytokens ON public.honeytokens AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_internal_loans ON public.internal_loans AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_invoice_items ON public.invoice_items AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_invoices ON public.invoices AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_iper_entries ON public.iper_entries AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_iso_audits ON public.iso_audits AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_medical_licenses ON public.medical_licenses AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_payroll_items ON public.payroll_items AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_payroll_periods ON public.payroll_periods AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_performance_evaluations ON public.performance_evaluations AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_performance_feedback ON public.performance_feedback AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_performance_objectives ON public.performance_objectives AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_purchase_order_items ON public.purchase_order_items AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_purchase_orders ON public.purchase_orders AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_qr_scan_events ON public.qr_scan_events AS PERMISSIVE FOR ALL TO authenticated USING (((tenant_id = current_tenant_id()) AND
CASE COALESCE(current_user_role(), 'guest'::text)
    WHEN 'worker'::text THEN (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))
    WHEN 'company_owner'::text THEN true
    WHEN 'human_resources'::text THEN true
    WHEN 'admin'::text THEN true
    WHEN 'manager'::text THEN true
    WHEN 'prevencionista'::text THEN true
    WHEN 'operador'::text THEN true
    WHEN 'developer'::text THEN true
    WHEN 'superadmin'::text THEN true
    ELSE false
END)) WITH CHECK (((tenant_id = current_tenant_id()) AND
CASE COALESCE(current_user_role(), 'guest'::text)
    WHEN 'worker'::text THEN (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))
    WHEN 'company_owner'::text THEN true
    WHEN 'human_resources'::text THEN true
    WHEN 'admin'::text THEN true
    WHEN 'manager'::text THEN true
    WHEN 'prevencionista'::text THEN true
    WHEN 'operador'::text THEN true
    WHEN 'developer'::text THEN true
    WHEN 'superadmin'::text THEN true
    ELSE false
END));
CREATE POLICY tenant_boundary_quote_items ON public.quote_items AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_quotes ON public.quotes AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_salary_advances ON public.salary_advances AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_security_alerts ON public.security_alerts AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_security_breach_reports ON public.security_breach_reports AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_security_talks ON public.security_talks AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_suppliers ON public.suppliers AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_training_attendance ON public.training_attendance AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_treasury_transactions ON public.treasury_transactions AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_vacation_balances ON public.vacation_balances AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_vacation_requests ON public.vacation_requests AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_worker_bank_accounts ON public.worker_bank_accounts AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_worker_discounts ON public.worker_discounts AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_worker_documents ON public.worker_documents AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_worker_payment_statements ON public.worker_payment_statements AS PERMISSIVE FOR ALL TO authenticated USING ((tenant_id = current_tenant_id())) WITH CHECK ((tenant_id = current_tenant_id()));
CREATE POLICY tenant_boundary_worker_requests ON public.worker_requests AS PERMISSIVE FOR ALL TO authenticated USING (((tenant_id = current_tenant_id()) AND
CASE COALESCE(current_user_role(), 'guest'::text)
    WHEN 'worker'::text THEN (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))
    WHEN 'company_owner'::text THEN true
    WHEN 'human_resources'::text THEN true
    WHEN 'admin'::text THEN true
    WHEN 'manager'::text THEN true
    WHEN 'prevencionista'::text THEN true
    WHEN 'operador'::text THEN true
    WHEN 'developer'::text THEN true
    WHEN 'superadmin'::text THEN true
    ELSE false
END)) WITH CHECK (((tenant_id = current_tenant_id()) AND
CASE COALESCE(current_user_role(), 'guest'::text)
    WHEN 'worker'::text THEN (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))
    WHEN 'company_owner'::text THEN true
    WHEN 'human_resources'::text THEN true
    WHEN 'admin'::text THEN true
    WHEN 'manager'::text THEN true
    WHEN 'prevencionista'::text THEN true
    WHEN 'operador'::text THEN true
    WHEN 'developer'::text THEN true
    WHEN 'superadmin'::text THEN true
    ELSE false
END));
CREATE POLICY tenant_owner_read ON public.tenants AS PERMISSIVE FOR SELECT TO authenticated USING ((is_platform_owner() OR (EXISTS ( SELECT 1
   FROM tenant_memberships m
  WHERE ((m.tenant_id = tenants.id) AND (lower(m.user_email) = current_user_email()) AND m.active)))));
CREATE POLICY tenant_owner_write ON public.tenants AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY tenant_role_templates_read ON public.tenant_role_permission_templates AS PERMISSIVE FOR SELECT TO authenticated USING (((tenant_id = current_tenant_id()) OR is_platform_owner() OR is_superadmin()));
CREATE POLICY tenant_role_templates_write ON public.tenant_role_permission_templates AS PERMISSIVE FOR ALL TO authenticated USING (((tenant_id = current_tenant_id()) OR is_platform_owner() OR is_superadmin())) WITH CHECK (((tenant_id = current_tenant_id()) OR is_platform_owner() OR is_superadmin()));
CREATE POLICY tenant_settings_platform_write ON public.tenant_settings AS PERMISSIVE FOR ALL TO authenticated USING (is_platform_owner()) WITH CHECK (is_platform_owner());
CREATE POLICY tenant_settings_select ON public.tenant_settings AS PERMISSIVE FOR SELECT TO authenticated USING ((is_platform_owner() OR (tenant_id = current_tenant_id())));
CREATE POLICY worker_bank_accounts_sensitive_access ON public.worker_bank_accounts AS RESTRICTIVE FOR ALL TO authenticated USING (((tenant_id = current_tenant_id()) AND (((current_user_role() = 'worker'::text) AND (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))) OR (current_user_role() = ANY (ARRAY['company_owner'::text, 'human_resources'::text, 'admin'::text, 'superadmin'::text, 'developer'::text]))))) WITH CHECK (((tenant_id = current_tenant_id()) AND (((current_user_role() = 'worker'::text) AND (NULLIF(regexp_replace(upper(COALESCE(worker_rut, ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text) = NULLIF(regexp_replace(upper(COALESCE(current_worker_rut(), ''::text)), '[.[:space:]-]'::text, ''::text, 'g'::text), ''::text))) OR (current_user_role() = ANY (ARRAY['company_owner'::text, 'human_resources'::text, 'admin'::text, 'superadmin'::text, 'developer'::text])))));


-- 10. Policies personalizadas de Storage (storage.objects es administrada por Supabase)
CREATE POLICY bjsigapp_mfa_aal2_storage_objects ON storage.objects AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT mfa_required_for_current_user()) OR (( SELECT (auth.jwt() ->> 'aal'::text)) = 'aal2'::text))) WITH CHECK (((NOT mfa_required_for_current_user()) OR (( SELECT (auth.jwt() ->> 'aal'::text)) = 'aal2'::text)));
CREATE POLICY gps_session_required ON storage.objects AS RESTRICTIVE FOR ALL TO authenticated USING (((NOT gps_gate_enabled()) OR gps_session_is_verified())) WITH CHECK (((NOT gps_gate_enabled()) OR gps_session_is_verified()));
CREATE POLICY v4_branding_owner_delete ON storage.objects AS PERMISSIVE FOR DELETE TO authenticated USING (((bucket_id = 'company-branding'::text) AND is_platform_owner()));
CREATE POLICY v4_branding_owner_update ON storage.objects AS PERMISSIVE FOR UPDATE TO authenticated USING (((bucket_id = 'company-branding'::text) AND is_platform_owner())) WITH CHECK (((bucket_id = 'company-branding'::text) AND is_platform_owner()));
CREATE POLICY v4_branding_owner_write ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'company-branding'::text) AND is_platform_owner()));
CREATE POLICY v4_branding_read ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = 'company-branding'::text) AND (((storage.foldername(name))[1] = (current_tenant_id())::text) OR is_platform_owner())));
CREATE POLICY v4_tenant_file_delete ON storage.objects AS PERMISSIVE FOR DELETE TO authenticated USING (((bucket_id = ANY (ARRAY['worker-photos'::text, 'treasury-invoices'::text])) AND ((storage.foldername(name))[1] = (current_tenant_id())::text)));
CREATE POLICY v4_tenant_file_insert ON storage.objects AS PERMISSIVE FOR INSERT TO authenticated WITH CHECK (((bucket_id = ANY (ARRAY['worker-photos'::text, 'treasury-invoices'::text])) AND ((storage.foldername(name))[1] = (current_tenant_id())::text)));
CREATE POLICY v4_tenant_file_read ON storage.objects AS PERMISSIVE FOR SELECT TO authenticated USING (((bucket_id = ANY (ARRAY['worker-photos'::text, 'treasury-invoices'::text])) AND ((storage.foldername(name))[1] = (current_tenant_id())::text)));
CREATE POLICY v4_tenant_file_update ON storage.objects AS PERMISSIVE FOR UPDATE TO authenticated USING (((bucket_id = ANY (ARRAY['worker-photos'::text, 'treasury-invoices'::text])) AND ((storage.foldername(name))[1] = (current_tenant_id())::text))) WITH CHECK (((bucket_id = ANY (ARRAY['worker-photos'::text, 'treasury-invoices'::text])) AND ((storage.foldername(name))[1] = (current_tenant_id())::text)));


-- 11. Permisos: revocar ACL por defecto en los objetos de aplicación y restaurar ACL de origen.
REVOKE ALL PRIVILEGES ON SCHEMA public, private FROM PUBLIC, anon, authenticated, service_role, authenticator;REVOKE ALL PRIVILEGES ON TABLE private.gps_capture_events FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE private.gps_gate_settings FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE private.gps_session_attestations FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.activity_logs FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.allowed_emails FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.ast_logs FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.attendance_rectifications FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.attendance_reports FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.attendance_time_sync FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.brain_graph_layout FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.brain_graph_links FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.brain_graph_nodes FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.circular_acknowledgments FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.circulars FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.cloud_documents FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.correction_requests FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.cphs_meetings FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.customers FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.daily_shifts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.data_consent FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.data_rights_requests FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.departments FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.epp_deliveries FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.epp_items FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.epp_logs FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.epp_returns FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.epp_stock FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.external_services FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.finiquito_records FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.harassment_reports FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.hhc_plan FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.honeytokens FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.incidents_ds44 FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.internal_loans FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.invoice_items FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.invoices FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.iper_entries FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.iso_audits FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.login_attempts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.medical_licenses FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.payroll_items FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.payroll_periods FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.performance_evaluations FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.performance_feedback FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.performance_objectives FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.public_landing_settings FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.purchase_order_items FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.purchase_orders FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.qr_scan_events FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.quote_items FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.quotes FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_billing_notices FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_customer_accounts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_customer_notifications FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_data_assets FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_data_audit_events FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_data_governance_profiles FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_data_incidents FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_data_requests FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_demo_operators FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_ip_access_rules FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_onboarding_deliveries FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_onboarding_profiles FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_plans FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_public_landing_settings FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_contacts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_contracts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_deployments FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_feature_overrides FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_subscriptions FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.saas_tenant_usage_daily FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.salary_advances FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.security_alerts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.security_breach_reports FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.security_talks FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.shift_assignments FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.shift_change_logs FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.shift_definitions FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.suppliers FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.system_config FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.tenant_branding FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.tenant_memberships FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.tenant_role_permission_templates FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.tenant_settings FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.tenants FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.training_attendance FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.trainings_ds44 FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.treasury_transactions FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.user_tenant_context FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.vacation_balances FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.vacation_requests FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.worker_bank_accounts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.worker_discounts FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.worker_documents FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.worker_payment_statements FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.worker_requests FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON TABLE public.workers FROM PUBLIC, anon, authenticated, service_role, authenticator;REVOKE ALL PRIVILEGES ON FUNCTION private.attendance_summary_unchecked(uuid, text, date, date) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.block_delete() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.qr_scan_events_seal() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.rectification_seal() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.validate_attendance_rectification_scan_event() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.validate_daily_shift_write() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION private.validate_qr_attendance_insert() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.acknowledge_saas_notification(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.apply_saas_plan(uuid, uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.apply_shift_assignment(text, uuid, text, date, date, text, text, integer[]) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attendance_actor_can_delete() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attendance_actor_can_write() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attendance_summary(uuid, text, date, date) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attendance_summary_authorized(uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attendance_time_tolerance_ms() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.attest_gps_session(double precision, double precision, double precision, timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.calculate_tenant_usage(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.calculate_tenant_usage_breakdown(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.check_allowed_email(text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.check_login_rate_limit(text, integer, integer) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.cleanup_login_attempts() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.clear_active_tenant() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.compute_indicators(date, date) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.compute_payroll_stats() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.create_saas_tenant(text, text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.current_tenant_id() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.current_user_email() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.current_user_role() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.current_worker_rut() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.deactivate_shift_assignment(uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.delete_worker_cascade(text, uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.dt_inspector_data(text, date, date, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.enforce_gps_session_access() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.epp_adjust_stock(uuid, text, integer) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.evaluate_saas_ip_access(uuid, inet) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_platform_operators() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_public_landing_settings() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_public_saas_landing() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_public_tenant_branding(text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_public_tenant_landing(text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_operational_events() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_plans() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_branding() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_data_catalog(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_ip_history(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_overview() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_trash() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_view_settings() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_tenant_workers(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_saas_worker_directory(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.fetch_tenant_role_templates(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.generate_attendance_report(text, text, date) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.get_effective_tenant_access(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.gps_gate_enabled() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.gps_session_is_verified() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_admin() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_dt_inspector() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_platform_identity(text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_platform_owner() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_superadmin() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.is_worker() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.mfa_required_for_current_user() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.my_tenants() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.protect_business_security_fields() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.protect_saas_notification_content() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.provision_tenant_access(uuid, text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.provision_worker_access(uuid, text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.publish_saas_notification(uuid, text, text, text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.record_saas_data_audit(uuid, text, text, uuid, text, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.refresh_tenant_usage_daily(uuid) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.replace_tenant_role_templates(uuid, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.respond_attendance_rectification(uuid, boolean, text, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.respond_attendance_report(uuid, boolean, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.restore_saas_tenant(uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.set_active_tenant(uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.set_saas_tenant_feature_override(uuid, text, boolean, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.set_saas_tenant_landing_enabled(uuid, boolean) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.set_saas_tenant_lifecycle(uuid, text, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.shift_actor_can_write() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.touch_saas_billing_notice_updated_at() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.touch_saas_governance_updated_at() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.touch_saas_ip_access_rule_updated_at() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.touch_saas_onboarding_profile_updated_at() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.touch_saas_tenant_contract_updated_at() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.trg_set_tenant_id() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.update_public_landing_settings(jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.update_saas_public_landing(boolean, text, text, text, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.update_saas_tenant_branding(uuid, text, text, text, text, boolean, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.update_saas_tenant_branding(uuid, text, text, text, text, boolean, text, jsonb) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.update_saas_tenant_default_view(uuid, text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.upsert_platform_operator(text, jsonb, uuid[], boolean) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.verify_attendance_chain() FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.verify_attendance_receipt(text) FROM PUBLIC, anon, authenticated, service_role, authenticator;
REVOKE ALL PRIVILEGES ON FUNCTION public.verify_saas_log_isolation() FROM PUBLIC, anon, authenticated, service_role, authenticator;
GRANT CREATE ON SCHEMA public TO service_role;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;
GRANT DELETE ON TABLE public.allowed_emails TO authenticated;
GRANT DELETE ON TABLE public.allowed_emails TO service_role;
GRANT DELETE ON TABLE public.attendance_rectifications TO service_role;
GRANT DELETE ON TABLE public.attendance_reports TO service_role;
GRANT DELETE ON TABLE public.attendance_time_sync TO service_role;
GRANT DELETE ON TABLE public.brain_graph_layout TO authenticated;
GRANT DELETE ON TABLE public.brain_graph_links TO authenticated;
GRANT DELETE ON TABLE public.brain_graph_nodes TO authenticated;
GRANT DELETE ON TABLE public.circular_acknowledgments TO authenticated;
GRANT DELETE ON TABLE public.circulars TO authenticated;
GRANT DELETE ON TABLE public.cloud_documents TO authenticated;
GRANT DELETE ON TABLE public.correction_requests TO authenticated;
GRANT DELETE ON TABLE public.customers TO authenticated;
GRANT DELETE ON TABLE public.daily_shifts TO authenticated;
GRANT DELETE ON TABLE public.departments TO authenticated;
GRANT DELETE ON TABLE public.epp_deliveries TO authenticated;
GRANT DELETE ON TABLE public.epp_items TO authenticated;
GRANT DELETE ON TABLE public.epp_logs TO authenticated;
GRANT DELETE ON TABLE public.epp_returns TO authenticated;
GRANT DELETE ON TABLE public.epp_stock TO authenticated;
GRANT DELETE ON TABLE public.external_services TO authenticated;
GRANT DELETE ON TABLE public.finiquito_records TO authenticated;
GRANT DELETE ON TABLE public.harassment_reports TO authenticated;
GRANT DELETE ON TABLE public.incidents_ds44 TO authenticated;
GRANT DELETE ON TABLE public.internal_loans TO authenticated;
GRANT DELETE ON TABLE public.invoice_items TO authenticated;
GRANT DELETE ON TABLE public.invoices TO authenticated;
GRANT DELETE ON TABLE public.iper_entries TO authenticated;
GRANT DELETE ON TABLE public.medical_licenses TO authenticated;
GRANT DELETE ON TABLE public.payroll_items TO authenticated;
GRANT DELETE ON TABLE public.payroll_periods TO authenticated;
GRANT DELETE ON TABLE public.performance_evaluations TO authenticated;
GRANT DELETE ON TABLE public.performance_feedback TO authenticated;
GRANT DELETE ON TABLE public.performance_objectives TO authenticated;
GRANT DELETE ON TABLE public.purchase_order_items TO authenticated;
GRANT DELETE ON TABLE public.purchase_orders TO authenticated;
GRANT DELETE ON TABLE public.quote_items TO authenticated;
GRANT DELETE ON TABLE public.quotes TO authenticated;
GRANT DELETE ON TABLE public.saas_data_assets TO authenticated;
GRANT DELETE ON TABLE public.saas_data_audit_events TO authenticated;
GRANT DELETE ON TABLE public.saas_data_governance_profiles TO authenticated;
GRANT DELETE ON TABLE public.saas_data_incidents TO authenticated;
GRANT DELETE ON TABLE public.saas_data_requests TO authenticated;
GRANT DELETE ON TABLE public.saas_ip_access_rules TO authenticated;
GRANT DELETE ON TABLE public.saas_onboarding_deliveries TO authenticated;
GRANT DELETE ON TABLE public.saas_onboarding_profiles TO authenticated;
GRANT DELETE ON TABLE public.saas_tenant_contacts TO authenticated;
GRANT DELETE ON TABLE public.saas_tenant_deployments TO authenticated;
GRANT DELETE ON TABLE public.saas_tenant_feature_overrides TO authenticated;
GRANT DELETE ON TABLE public.saas_tenant_subscriptions TO authenticated;
GRANT DELETE ON TABLE public.saas_tenant_usage_daily TO authenticated;
GRANT DELETE ON TABLE public.salary_advances TO authenticated;
GRANT DELETE ON TABLE public.security_alerts TO authenticated;
GRANT DELETE ON TABLE public.security_breach_reports TO authenticated;
GRANT DELETE ON TABLE public.security_talks TO authenticated;
GRANT DELETE ON TABLE public.shift_assignments TO authenticated;
GRANT DELETE ON TABLE public.shift_change_logs TO authenticated;
GRANT DELETE ON TABLE public.shift_definitions TO authenticated;
GRANT DELETE ON TABLE public.suppliers TO authenticated;
GRANT DELETE ON TABLE public.system_config TO authenticated;
GRANT DELETE ON TABLE public.tenant_memberships TO authenticated;
GRANT DELETE ON TABLE public.tenant_settings TO authenticated;
GRANT DELETE ON TABLE public.tenants TO authenticated;
GRANT DELETE ON TABLE public.training_attendance TO authenticated;
GRANT DELETE ON TABLE public.trainings_ds44 TO authenticated;
GRANT DELETE ON TABLE public.treasury_transactions TO authenticated;
GRANT DELETE ON TABLE public.user_tenant_context TO authenticated;
GRANT DELETE ON TABLE public.vacation_balances TO authenticated;
GRANT DELETE ON TABLE public.vacation_requests TO authenticated;
GRANT DELETE ON TABLE public.worker_bank_accounts TO authenticated;
GRANT DELETE ON TABLE public.worker_discounts TO authenticated;
GRANT DELETE ON TABLE public.worker_documents TO authenticated;
GRANT DELETE ON TABLE public.worker_payment_statements TO authenticated;
GRANT DELETE ON TABLE public.workers TO authenticated;
GRANT INSERT ON TABLE public.allowed_emails TO authenticated;
GRANT INSERT ON TABLE public.attendance_rectifications TO authenticated;
GRANT INSERT ON TABLE public.attendance_rectifications TO service_role;
GRANT INSERT ON TABLE public.attendance_reports TO service_role;
GRANT INSERT ON TABLE public.attendance_time_sync TO service_role;
GRANT INSERT ON TABLE public.brain_graph_layout TO authenticated;
GRANT INSERT ON TABLE public.brain_graph_links TO authenticated;
GRANT INSERT ON TABLE public.brain_graph_nodes TO authenticated;
GRANT INSERT ON TABLE public.circular_acknowledgments TO authenticated;
GRANT INSERT ON TABLE public.circulars TO authenticated;
GRANT INSERT ON TABLE public.cloud_documents TO authenticated;
GRANT INSERT ON TABLE public.correction_requests TO authenticated;
GRANT INSERT ON TABLE public.customers TO authenticated;
GRANT INSERT ON TABLE public.daily_shifts TO authenticated;
GRANT INSERT ON TABLE public.departments TO authenticated;
GRANT INSERT ON TABLE public.epp_deliveries TO authenticated;
GRANT INSERT ON TABLE public.epp_items TO authenticated;
GRANT INSERT ON TABLE public.epp_logs TO authenticated;
GRANT INSERT ON TABLE public.epp_returns TO authenticated;
GRANT INSERT ON TABLE public.epp_stock TO authenticated;
GRANT INSERT ON TABLE public.external_services TO authenticated;
GRANT INSERT ON TABLE public.finiquito_records TO authenticated;
GRANT INSERT ON TABLE public.harassment_reports TO authenticated;
GRANT INSERT ON TABLE public.incidents_ds44 TO authenticated;
GRANT INSERT ON TABLE public.internal_loans TO authenticated;
GRANT INSERT ON TABLE public.invoice_items TO authenticated;
GRANT INSERT ON TABLE public.invoices TO authenticated;
GRANT INSERT ON TABLE public.iper_entries TO authenticated;
GRANT INSERT ON TABLE public.medical_licenses TO authenticated;
GRANT INSERT ON TABLE public.payroll_items TO authenticated;
GRANT INSERT ON TABLE public.payroll_periods TO authenticated;
GRANT INSERT ON TABLE public.performance_evaluations TO authenticated;
GRANT INSERT ON TABLE public.performance_feedback TO authenticated;
GRANT INSERT ON TABLE public.performance_objectives TO authenticated;
GRANT INSERT ON TABLE public.purchase_order_items TO authenticated;
GRANT INSERT ON TABLE public.purchase_orders TO authenticated;
GRANT INSERT ON TABLE public.qr_scan_events TO authenticated;
GRANT INSERT ON TABLE public.quote_items TO authenticated;
GRANT INSERT ON TABLE public.quotes TO authenticated;
GRANT INSERT ON TABLE public.saas_data_assets TO authenticated;
GRANT INSERT ON TABLE public.saas_data_audit_events TO authenticated;
GRANT INSERT ON TABLE public.saas_data_governance_profiles TO authenticated;
GRANT INSERT ON TABLE public.saas_data_incidents TO authenticated;
GRANT INSERT ON TABLE public.saas_data_requests TO authenticated;
GRANT INSERT ON TABLE public.saas_ip_access_rules TO authenticated;
GRANT INSERT ON TABLE public.saas_onboarding_deliveries TO authenticated;
GRANT INSERT ON TABLE public.saas_onboarding_profiles TO authenticated;
GRANT INSERT ON TABLE public.saas_tenant_contacts TO authenticated;
GRANT INSERT ON TABLE public.saas_tenant_deployments TO authenticated;
GRANT INSERT ON TABLE public.saas_tenant_feature_overrides TO authenticated;
GRANT INSERT ON TABLE public.saas_tenant_subscriptions TO authenticated;
GRANT INSERT ON TABLE public.saas_tenant_usage_daily TO authenticated;
GRANT INSERT ON TABLE public.salary_advances TO authenticated;
GRANT INSERT ON TABLE public.security_alerts TO authenticated;
GRANT INSERT ON TABLE public.security_breach_reports TO authenticated;
GRANT INSERT ON TABLE public.security_talks TO authenticated;
GRANT INSERT ON TABLE public.shift_assignments TO authenticated;
GRANT INSERT ON TABLE public.shift_change_logs TO authenticated;
GRANT INSERT ON TABLE public.shift_definitions TO authenticated;
GRANT INSERT ON TABLE public.suppliers TO authenticated;
GRANT INSERT ON TABLE public.system_config TO authenticated;
GRANT INSERT ON TABLE public.tenant_memberships TO authenticated;
GRANT INSERT ON TABLE public.tenant_settings TO authenticated;
GRANT INSERT ON TABLE public.tenants TO authenticated;
GRANT INSERT ON TABLE public.training_attendance TO authenticated;
GRANT INSERT ON TABLE public.trainings_ds44 TO authenticated;
GRANT INSERT ON TABLE public.treasury_transactions TO authenticated;
GRANT INSERT ON TABLE public.user_tenant_context TO authenticated;
GRANT INSERT ON TABLE public.vacation_balances TO authenticated;
GRANT INSERT ON TABLE public.vacation_requests TO authenticated;
GRANT INSERT ON TABLE public.worker_bank_accounts TO authenticated;
GRANT INSERT ON TABLE public.worker_discounts TO authenticated;
GRANT INSERT ON TABLE public.worker_documents TO authenticated;
GRANT INSERT ON TABLE public.worker_payment_statements TO authenticated;
GRANT INSERT ON TABLE public.worker_requests TO authenticated;
GRANT INSERT ON TABLE public.workers TO authenticated;
GRANT MAINTAIN ON TABLE public.attendance_rectifications TO service_role;
GRANT MAINTAIN ON TABLE public.attendance_reports TO service_role;
GRANT MAINTAIN ON TABLE public.attendance_time_sync TO service_role;
GRANT REFERENCES ON TABLE public.attendance_rectifications TO service_role;
GRANT REFERENCES ON TABLE public.attendance_reports TO service_role;
GRANT REFERENCES ON TABLE public.attendance_time_sync TO service_role;
GRANT SELECT ON TABLE public.activity_logs TO authenticated;
GRANT SELECT ON TABLE public.allowed_emails TO authenticated;
GRANT SELECT ON TABLE public.allowed_emails TO service_role;
GRANT SELECT ON TABLE public.attendance_rectifications TO authenticated;
GRANT SELECT ON TABLE public.attendance_rectifications TO service_role;
GRANT SELECT ON TABLE public.attendance_reports TO authenticated;
GRANT SELECT ON TABLE public.attendance_reports TO service_role;
GRANT SELECT ON TABLE public.attendance_time_sync TO authenticated;
GRANT SELECT ON TABLE public.attendance_time_sync TO service_role;
GRANT SELECT ON TABLE public.brain_graph_layout TO authenticated;
GRANT SELECT ON TABLE public.brain_graph_links TO authenticated;
GRANT SELECT ON TABLE public.brain_graph_nodes TO authenticated;
GRANT SELECT ON TABLE public.circular_acknowledgments TO authenticated;
GRANT SELECT ON TABLE public.circulars TO authenticated;
GRANT SELECT ON TABLE public.cloud_documents TO authenticated;
GRANT SELECT ON TABLE public.correction_requests TO authenticated;
GRANT SELECT ON TABLE public.customers TO authenticated;
GRANT SELECT ON TABLE public.daily_shifts TO authenticated;
GRANT SELECT ON TABLE public.departments TO authenticated;
GRANT SELECT ON TABLE public.epp_deliveries TO authenticated;
GRANT SELECT ON TABLE public.epp_items TO authenticated;
GRANT SELECT ON TABLE public.epp_logs TO authenticated;
GRANT SELECT ON TABLE public.epp_returns TO authenticated;
GRANT SELECT ON TABLE public.epp_stock TO authenticated;
GRANT SELECT ON TABLE public.external_services TO authenticated;
GRANT SELECT ON TABLE public.finiquito_records TO authenticated;
GRANT SELECT ON TABLE public.harassment_reports TO authenticated;
GRANT SELECT ON TABLE public.incidents_ds44 TO authenticated;
GRANT SELECT ON TABLE public.internal_loans TO authenticated;
GRANT SELECT ON TABLE public.invoice_items TO authenticated;
GRANT SELECT ON TABLE public.invoices TO authenticated;
GRANT SELECT ON TABLE public.iper_entries TO authenticated;
GRANT SELECT ON TABLE public.medical_licenses TO authenticated;
GRANT SELECT ON TABLE public.payroll_items TO authenticated;
GRANT SELECT ON TABLE public.payroll_periods TO authenticated;
GRANT SELECT ON TABLE public.performance_evaluations TO authenticated;
GRANT SELECT ON TABLE public.performance_feedback TO authenticated;
GRANT SELECT ON TABLE public.performance_objectives TO authenticated;
GRANT SELECT ON TABLE public.purchase_order_items TO authenticated;
GRANT SELECT ON TABLE public.purchase_orders TO authenticated;
GRANT SELECT ON TABLE public.qr_scan_events TO authenticated;
GRANT SELECT ON TABLE public.quote_items TO authenticated;
GRANT SELECT ON TABLE public.quotes TO authenticated;
GRANT SELECT ON TABLE public.saas_data_assets TO authenticated;
GRANT SELECT ON TABLE public.saas_data_audit_events TO authenticated;
GRANT SELECT ON TABLE public.saas_data_governance_profiles TO authenticated;
GRANT SELECT ON TABLE public.saas_data_incidents TO authenticated;
GRANT SELECT ON TABLE public.saas_data_requests TO authenticated;
GRANT SELECT ON TABLE public.saas_ip_access_rules TO authenticated;
GRANT SELECT ON TABLE public.saas_onboarding_deliveries TO authenticated;
GRANT SELECT ON TABLE public.saas_onboarding_profiles TO authenticated;
GRANT SELECT ON TABLE public.saas_tenant_contacts TO authenticated;
GRANT SELECT ON TABLE public.saas_tenant_deployments TO authenticated;
GRANT SELECT ON TABLE public.saas_tenant_feature_overrides TO authenticated;
GRANT SELECT ON TABLE public.saas_tenant_subscriptions TO authenticated;
GRANT SELECT ON TABLE public.saas_tenant_usage_daily TO authenticated;
GRANT SELECT ON TABLE public.salary_advances TO authenticated;
GRANT SELECT ON TABLE public.security_alerts TO authenticated;
GRANT SELECT ON TABLE public.security_breach_reports TO authenticated;
GRANT SELECT ON TABLE public.security_talks TO authenticated;
GRANT SELECT ON TABLE public.shift_assignments TO authenticated;
GRANT SELECT ON TABLE public.shift_change_logs TO authenticated;
GRANT SELECT ON TABLE public.shift_definitions TO authenticated;
GRANT SELECT ON TABLE public.suppliers TO authenticated;
GRANT SELECT ON TABLE public.system_config TO anon;
GRANT SELECT ON TABLE public.system_config TO authenticated;
GRANT SELECT ON TABLE public.tenant_memberships TO authenticated;
GRANT SELECT ON TABLE public.tenant_memberships TO service_role;
GRANT SELECT ON TABLE public.tenant_settings TO authenticated;
GRANT SELECT ON TABLE public.tenants TO authenticated;
GRANT SELECT ON TABLE public.training_attendance TO authenticated;
GRANT SELECT ON TABLE public.trainings_ds44 TO authenticated;
GRANT SELECT ON TABLE public.treasury_transactions TO authenticated;
GRANT SELECT ON TABLE public.user_tenant_context TO authenticated;
GRANT SELECT ON TABLE public.vacation_balances TO authenticated;
GRANT SELECT ON TABLE public.vacation_requests TO authenticated;
GRANT SELECT ON TABLE public.worker_bank_accounts TO authenticated;
GRANT SELECT ON TABLE public.worker_discounts TO authenticated;
GRANT SELECT ON TABLE public.worker_documents TO authenticated;
GRANT SELECT ON TABLE public.worker_payment_statements TO authenticated;
GRANT SELECT ON TABLE public.worker_requests TO authenticated;
GRANT SELECT ON TABLE public.workers TO authenticated;
GRANT SELECT ON TABLE public.workers TO service_role;
GRANT TRIGGER ON TABLE public.attendance_rectifications TO service_role;
GRANT TRIGGER ON TABLE public.attendance_reports TO service_role;
GRANT TRIGGER ON TABLE public.attendance_time_sync TO service_role;
GRANT TRUNCATE ON TABLE public.attendance_rectifications TO service_role;
GRANT TRUNCATE ON TABLE public.attendance_reports TO service_role;
GRANT TRUNCATE ON TABLE public.attendance_time_sync TO service_role;
GRANT UPDATE ON TABLE public.allowed_emails TO authenticated;
GRANT UPDATE ON TABLE public.allowed_emails TO service_role;
GRANT UPDATE ON TABLE public.attendance_rectifications TO service_role;
GRANT UPDATE ON TABLE public.attendance_reports TO service_role;
GRANT UPDATE ON TABLE public.attendance_time_sync TO service_role;
GRANT UPDATE ON TABLE public.brain_graph_layout TO authenticated;
GRANT UPDATE ON TABLE public.brain_graph_links TO authenticated;
GRANT UPDATE ON TABLE public.brain_graph_nodes TO authenticated;
GRANT UPDATE ON TABLE public.circular_acknowledgments TO authenticated;
GRANT UPDATE ON TABLE public.circulars TO authenticated;
GRANT UPDATE ON TABLE public.cloud_documents TO authenticated;
GRANT UPDATE ON TABLE public.correction_requests TO authenticated;
GRANT UPDATE ON TABLE public.customers TO authenticated;
GRANT UPDATE ON TABLE public.daily_shifts TO authenticated;
GRANT UPDATE ON TABLE public.departments TO authenticated;
GRANT UPDATE ON TABLE public.epp_deliveries TO authenticated;
GRANT UPDATE ON TABLE public.epp_items TO authenticated;
GRANT UPDATE ON TABLE public.epp_logs TO authenticated;
GRANT UPDATE ON TABLE public.epp_returns TO authenticated;
GRANT UPDATE ON TABLE public.epp_stock TO authenticated;
GRANT UPDATE ON TABLE public.external_services TO authenticated;
GRANT UPDATE ON TABLE public.finiquito_records TO authenticated;
GRANT UPDATE ON TABLE public.harassment_reports TO authenticated;
GRANT UPDATE ON TABLE public.incidents_ds44 TO authenticated;
GRANT UPDATE ON TABLE public.internal_loans TO authenticated;
GRANT UPDATE ON TABLE public.invoice_items TO authenticated;
GRANT UPDATE ON TABLE public.invoices TO authenticated;
GRANT UPDATE ON TABLE public.iper_entries TO authenticated;
GRANT UPDATE ON TABLE public.medical_licenses TO authenticated;
GRANT UPDATE ON TABLE public.payroll_items TO authenticated;
GRANT UPDATE ON TABLE public.payroll_periods TO authenticated;
GRANT UPDATE ON TABLE public.performance_evaluations TO authenticated;
GRANT UPDATE ON TABLE public.performance_feedback TO authenticated;
GRANT UPDATE ON TABLE public.performance_objectives TO authenticated;
GRANT UPDATE ON TABLE public.purchase_order_items TO authenticated;
GRANT UPDATE ON TABLE public.purchase_orders TO authenticated;
GRANT UPDATE ON TABLE public.qr_scan_events TO authenticated;
GRANT UPDATE ON TABLE public.quote_items TO authenticated;
GRANT UPDATE ON TABLE public.quotes TO authenticated;
GRANT UPDATE ON TABLE public.saas_data_assets TO authenticated;
GRANT UPDATE ON TABLE public.saas_data_audit_events TO authenticated;
GRANT UPDATE ON TABLE public.saas_data_governance_profiles TO authenticated;
GRANT UPDATE ON TABLE public.saas_data_incidents TO authenticated;
GRANT UPDATE ON TABLE public.saas_data_requests TO authenticated;
GRANT UPDATE ON TABLE public.saas_ip_access_rules TO authenticated;
GRANT UPDATE ON TABLE public.saas_onboarding_deliveries TO authenticated;
GRANT UPDATE ON TABLE public.saas_onboarding_profiles TO authenticated;
GRANT UPDATE ON TABLE public.saas_tenant_contacts TO authenticated;
GRANT UPDATE ON TABLE public.saas_tenant_deployments TO authenticated;
GRANT UPDATE ON TABLE public.saas_tenant_feature_overrides TO authenticated;
GRANT UPDATE ON TABLE public.saas_tenant_subscriptions TO authenticated;
GRANT UPDATE ON TABLE public.saas_tenant_usage_daily TO authenticated;
GRANT UPDATE ON TABLE public.salary_advances TO authenticated;
GRANT UPDATE ON TABLE public.security_alerts TO authenticated;
GRANT UPDATE ON TABLE public.security_breach_reports TO authenticated;
GRANT UPDATE ON TABLE public.security_talks TO authenticated;
GRANT UPDATE ON TABLE public.shift_assignments TO authenticated;
GRANT UPDATE ON TABLE public.shift_change_logs TO authenticated;
GRANT UPDATE ON TABLE public.shift_definitions TO authenticated;
GRANT UPDATE ON TABLE public.suppliers TO authenticated;
GRANT UPDATE ON TABLE public.system_config TO authenticated;
GRANT UPDATE ON TABLE public.tenant_memberships TO authenticated;
GRANT UPDATE ON TABLE public.tenant_settings TO authenticated;
GRANT UPDATE ON TABLE public.tenants TO authenticated;
GRANT UPDATE ON TABLE public.training_attendance TO authenticated;
GRANT UPDATE ON TABLE public.trainings_ds44 TO authenticated;
GRANT UPDATE ON TABLE public.treasury_transactions TO authenticated;
GRANT UPDATE ON TABLE public.user_tenant_context TO authenticated;
GRANT UPDATE ON TABLE public.vacation_balances TO authenticated;
GRANT UPDATE ON TABLE public.vacation_requests TO authenticated;
GRANT UPDATE ON TABLE public.worker_bank_accounts TO authenticated;
GRANT UPDATE ON TABLE public.worker_discounts TO authenticated;
GRANT UPDATE ON TABLE public.worker_documents TO authenticated;
GRANT UPDATE ON TABLE public.worker_payment_statements TO authenticated;
GRANT UPDATE ON TABLE public.worker_requests TO authenticated;
GRANT UPDATE ON TABLE public.workers TO authenticated;
GRANT EXECUTE ON FUNCTION public.acknowledge_saas_notification(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_saas_plan(uuid, uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_shift_assignment(text, uuid, text, date, date, text, text, integer[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.attendance_actor_can_delete() TO authenticated;
GRANT EXECUTE ON FUNCTION public.attendance_actor_can_write() TO authenticated;
GRANT EXECUTE ON FUNCTION public.attendance_summary(uuid, text, date, date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.attendance_time_tolerance_ms() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.attest_gps_session(double precision, double precision, double precision, timestamp with time zone) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_login_rate_limit(text, integer, integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_login_attempts() TO service_role;
GRANT EXECUTE ON FUNCTION public.clear_active_tenant() TO authenticated;
GRANT EXECUTE ON FUNCTION public.compute_indicators(date, date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.compute_payroll_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_saas_tenant(text, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_tenant_id() TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_user_email() TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_user_role() TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_worker_rut() TO authenticated;
GRANT EXECUTE ON FUNCTION public.deactivate_shift_assignment(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.dt_inspector_data(text, date, date, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.enforce_gps_session_access() TO anon;
GRANT EXECUTE ON FUNCTION public.enforce_gps_session_access() TO authenticated;
GRANT EXECUTE ON FUNCTION public.enforce_gps_session_access() TO authenticator;
GRANT EXECUTE ON FUNCTION public.enforce_gps_session_access() TO service_role;
GRANT EXECUTE ON FUNCTION public.epp_adjust_stock(uuid, text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.evaluate_saas_ip_access(uuid, inet) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_platform_operators() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_public_landing_settings() TO anon;
GRANT EXECUTE ON FUNCTION public.fetch_public_landing_settings() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_public_saas_landing() TO anon;
GRANT EXECUTE ON FUNCTION public.fetch_public_saas_landing() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_public_tenant_branding(text) TO anon;
GRANT EXECUTE ON FUNCTION public.fetch_public_tenant_branding(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_public_tenant_landing(text) TO anon;
GRANT EXECUTE ON FUNCTION public.fetch_public_tenant_landing(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_operational_events() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_plans() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_branding() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_data_catalog(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_ip_history(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_overview() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_trash() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_view_settings() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_tenant_workers(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_saas_worker_directory(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_tenant_role_templates(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.generate_attendance_report(text, text, date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_effective_tenant_access(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.gps_gate_enabled() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gps_gate_enabled() TO service_role;
GRANT EXECUTE ON FUNCTION public.gps_session_is_verified() TO authenticated;
GRANT EXECUTE ON FUNCTION public.gps_session_is_verified() TO service_role;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_dt_inspector() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_platform_owner() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_superadmin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_worker() TO authenticated;
GRANT EXECUTE ON FUNCTION public.mfa_required_for_current_user() TO authenticated;
GRANT EXECUTE ON FUNCTION public.my_tenants() TO authenticated;
GRANT EXECUTE ON FUNCTION public.provision_tenant_access(uuid, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.provision_worker_access(uuid, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_saas_notification(uuid, text, text, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.record_saas_data_audit(uuid, text, text, uuid, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.refresh_tenant_usage_daily(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.replace_tenant_role_templates(uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.respond_attendance_rectification(uuid, boolean, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.respond_attendance_report(uuid, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.restore_saas_tenant(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_active_tenant(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_saas_tenant_feature_override(uuid, text, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_saas_tenant_landing_enabled(uuid, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_saas_tenant_lifecycle(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.shift_actor_can_write() TO authenticated;
GRANT EXECUTE ON FUNCTION public.touch_saas_billing_notice_updated_at() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.touch_saas_governance_updated_at() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.touch_saas_ip_access_rule_updated_at() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.touch_saas_onboarding_profile_updated_at() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.touch_saas_tenant_contract_updated_at() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.trg_set_tenant_id() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.update_public_landing_settings(jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_saas_public_landing(boolean, text, text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_saas_tenant_branding(uuid, text, text, text, text, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_saas_tenant_branding(uuid, text, text, text, text, boolean, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_saas_tenant_default_view(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.upsert_platform_operator(text, jsonb, uuid[], boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_attendance_chain() TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_attendance_receipt(text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.verify_attendance_receipt(text) TO anon;
GRANT EXECUTE ON FUNCTION public.verify_attendance_receipt(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_saas_log_isolation() TO authenticated;


COMMIT;
