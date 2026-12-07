import { useState, useMemo } from "react";
import { Spinner } from "@/components/ui";
import { normalizeRut } from "@/lib/rut";
import { EppQrConfirm } from "@/components/EppQrConfirm";
import type { AppData } from "@/hooks/useAppData";
import type { Tab, ModalMode } from "./epp-warehouse/types";
import { EppModal } from "./epp-warehouse/EppModal";
import { TerrainEppTab } from "./epp-warehouse/TerrainEppTab";
import { InventoryTab } from "./epp-warehouse/InventoryTab";
import { HistoryTab } from "./epp-warehouse/HistoryTab";
import { ReturnsTab } from "./epp-warehouse/ReturnsTab";
import { DeliverTab } from "./epp-warehouse/DeliverTab";
import { WarehouseTabs, WarehouseToolbar } from "./epp-warehouse/WarehouseToolbar";
import { useEppWarehouseData } from "./epp-warehouse/useEppWarehouseData";
import { useEppActions } from "./epp-warehouse/useEppActions";
import { getEppPermissions } from "./epp-warehouse/permissions";

export function EppWarehouseView({
  data,
  userRole,
  permissions,
}: {
  data: AppData;
  userRole: string;
  permissions?: Record<string, boolean>;
}) {
  const { workers } = data;
  const perms = getEppPermissions(userRole, permissions);
  const [tab, setTab] = useState<Tab>("stock");
  const { items, stock, deliveries, returns, loading, loadAll } = useEppWarehouseData();
  const [modalMode, setModalMode] = useState<ModalMode | null>(null);

  const itemNameMap = useMemo(() => new Map(items.map((i) => [i.id, i.name])), [items]);
  const workerNameMap = useMemo(() => new Map(workers.map((w) => [w.rut, w.full_name])), [workers]);
  const lowStockCount = useMemo(
    () => stock.filter((s) => s.quantity <= s.min_quantity).length,
    [stock],
  );

  const actions = useEppActions({
    stock,
    deliveries,
    itemNameMap,
    workerNameMap,
    canManageItems: perms.canManageItems,
    loadAll,
    closeModal: () => setModalMode(null),
  });

  if (loading) return <Spinner />;

  const { qrConfirm } = actions;

  return (
    <div className="space-y-5">
      <WarehouseToolbar
        lowStockCount={lowStockCount}
        isBodeguero={perms.isBodeguero}
        canManageStock={perms.canManageStock}
        canManageItems={perms.canManageItems}
        onOpenModal={setModalMode}
      />
      <WarehouseTabs tab={tab} onChange={setTab} />

      {tab === "stock" && (
        <InventoryTab
          items={items}
          stock={stock}
          canManageItems={perms.canManageItems}
          canDeleteEpp={perms.canDeleteEpp}
          onDeleteItem={actions.deleteItem}
        />
      )}

      {tab === "deliver" && (
        <DeliverTab
          canDeliver={perms.canDeliver}
          workers={workers}
          items={items}
          stock={stock}
          deliveries={deliveries}
          delivering={actions.delivering}
          onDeliverQr={actions.deliverWithQr}
          onDeliverQuick={actions.deliverQuick}
        />
      )}

      {tab === "history" && (
        <HistoryTab
          deliveries={deliveries}
          itemNameMap={itemNameMap}
          workerNameMap={workerNameMap}
        />
      )}

      {tab === "returns" && (
        <ReturnsTab
          returns={returns}
          canReturn={perms.canReturn}
          itemNameMap={itemNameMap}
          workerNameMap={workerNameMap}
          onRegisterReturn={() => setModalMode("return")}
        />
      )}

      {tab === "terrain" && (
        <TerrainEppTab
          data={data}
          canDeliver={perms.canDeliver}
          canDeleteEpp={perms.canDeleteEpp}
        />
      )}

      {modalMode && (
        <EppModal
          mode={modalMode}
          items={items}
          workers={workers}
          deliveries={deliveries}
          stock={stock}
          onClose={() => setModalMode(null)}
          onSaveItem={actions.saveItem}
          onReturn={actions.registerReturn}
          onRestock={actions.restock}
          delivering={actions.delivering}
        />
      )}

      {qrConfirm && (
        <EppQrConfirm
          expectedRut={qrConfirm.deliverForm.worker_rut}
          workerName={
            workerNameMap.get(normalizeRut(qrConfirm.deliverForm.worker_rut)) ??
            qrConfirm.deliverForm.worker_rut
          }
          onConfirm={(rut) => actions.resolveQr(rut)}
          onSkip={() => actions.resolveQr(null)}
          onClose={actions.cancelQr}
        />
      )}
    </div>
  );
}
