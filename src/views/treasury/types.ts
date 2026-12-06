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

export type Tab = "transactions" | "arqueo" | "suppliers" | "services";

export const fmt = (n: number) => `$${Math.round(n).toLocaleString("es-CL")}`;
export const MONTH_LABELS = [
  "Enero",
  "Febrero",
  "Marzo",
  "Abril",
  "Mayo",
  "Junio",
  "Julio",
  "Agosto",
  "Septiembre",
  "Octubre",
  "Noviembre",
  "Diciembre",
];
export function monthLabel(ym: string) {
  const [y, m] = ym.split("-");
  return `${MONTH_LABELS[Number(m) - 1] ?? m} ${y}`;
}
