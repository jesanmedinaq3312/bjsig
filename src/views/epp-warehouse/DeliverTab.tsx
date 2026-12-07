import type { ComponentProps } from "react";
import { ArrowDownToLine, QrCode } from "lucide-react";
import { Card, CardHeader, EmptyState } from "@/components/ui";
import { QuickDeliverForm } from "./QuickDeliverForm";

export function DeliverTab({
  canDeliver,
  ...formProps
}: { canDeliver: boolean } & ComponentProps<typeof QuickDeliverForm>) {
  return (
    <Card>
      <CardHeader
        title="Entregar EPP a Trabajador"
        subtitle="Selecciona el trabajador y el equipo a entregar"
      />
      {canDeliver ? (
        <div className="p-4 space-y-4">
          <div className="flex items-center gap-2 p-3 rounded-lg bg-blue-50 border border-blue-100">
            <QrCode size={16} className="text-blue-600 shrink-0" />
            <p className="text-xs text-blue-700">
              Usa <strong>Confirmar con QR</strong> para validar la identidad escaneando la tarjeta
              del trabajador, o <strong>Registro rapido</strong> para entregar directamente como
              excepcion auditada.
            </p>
          </div>
          <QuickDeliverForm {...formProps} />
        </div>
      ) : (
        <EmptyState
          message="No tienes permisos para entregar EPP"
          icon={<ArrowDownToLine size={32} />}
        />
      )}
    </Card>
  );
}
