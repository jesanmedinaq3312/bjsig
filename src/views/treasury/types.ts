export interface Supplier {
  id: string;
  name: string;
  rut: string | null;
  contact_name: string | null;
  contact_email: string | null;
  contact_phone: string | null;
  category: string;
  payment_terms: string | null;
  is_active: boolean;
  notes: string | null;
}

export interface TreasuryTx {
  id: string;
  type: "ingreso" | "egreso";
  category: string;
  amount: number;
  transaction_date: string;
  description: string;
  supplier_id: string | null;
  worker_rut: string | null;
  invoice_number: string | null;
  invoice_file_path: string | null;
  payment_method: string;
  status: string;
  created_by: string | null;
}

export interface ExternalService {
  id: string;
  service_name: string;
  supplier_id: string | null;
  category: string;
  monthly_cost: number;
  start_date: string;
  end_date: string | null;
  is_active: boolean;
  notes: string | null;
}

export type TransactionForm = {
  type: string;
  category: string;
  amount: number;
  transaction_date: string;
  description: string;
  supplier_id: string;
  worker_rut: string;
  invoice_number: string;
  payment_method: string;
  status: string;
  invoice_file: File | null;
};

export type SupplierForm = {
  name: string;
  rut: string;
  contact_name: string;
  contact_email: string;
  contact_phone: string;
  category: string;
  payment_terms: string;
  notes: string;
};

export type ServiceForm = {
  service_name: string;
  supplier_id: string;
  category: string;
  monthly_cost: number;
  start_date: string;
  end_date: string;
  notes: string;
};

export type Tab = "transactions" | "arqueo" | "suppliers" | "services";

export const TX_CATEGORIES = [
  "General",
  "Salarios",
  "EPP",
  "Herramientas",
  "Transporte",
  "Servicios",
  "Arriendo",
  "Utilidades",
  "Impuestos",
  "Mantención",
  "Seguridad",
  "Otros",
];
export const SUPPLIER_CATEGORIES = [
  "General",
  "EPP",
  "Herramientas",
  "Transporte",
  "Servicios Profesionales",
  "Insumos",
  "Mantención",
  "Seguridad",
  "Otro",
];
export const SERVICE_CATEGORIES = [
  "General",
  "Limpieza",
  "Seguridad",
  "Transporte",
  "Mantención",
  "Consultoría",
  "Contabilidad",
  "Legal",
  "Tecnología",
  "Otros",
];
export const PAYMENT_METHODS = ["Transferencia", "Efectivo", "Cheque", "Tarjeta", "Webpay", "Otro"];
