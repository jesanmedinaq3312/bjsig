export const formatCurrency = (value: number) => `$${Math.round(value).toLocaleString("es-CL")}`;

const MONTH_LABELS = [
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
  const [year, month] = ym.split("-");
  return `${MONTH_LABELS[Number(month) - 1] ?? month} ${year}`;
}
