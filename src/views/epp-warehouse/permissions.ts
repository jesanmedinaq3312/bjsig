export type EppPermissions = {
  canDeliver: boolean;
  canReturn: boolean;
  canManageStock: boolean;
  canManageItems: boolean;
  canDeleteEpp: boolean;
  isBodeguero: boolean;
};

export function getEppPermissions(
  userRole: string,
  permissions?: Record<string, boolean>,
): EppPermissions {
  const unrestricted = userRole === "superadmin" || userRole === "developer";
  const has = (key: string) => unrestricted || permissions?.[key] === true;
  const canDeliver = has("can_epp_deliver");
  const canReturn = has("can_epp_return");
  const canManageStock = has("can_epp_manage_stock");
  const canManageItems = has("can_epp_manage_items");
  const canDeleteEpp = has("can_delete_epp");
  const isBodeguero =
    !unrestricted && (canDeliver || canReturn) && !canManageItems && !canManageStock;
  return { canDeliver, canReturn, canManageStock, canManageItems, canDeleteEpp, isBodeguero };
}
