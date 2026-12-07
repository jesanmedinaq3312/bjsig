import { useState } from "react";
import { Eye, X } from "lucide-react";
import { Button, Select } from "@/components/ui";
import {
  DEFAULT_PERMISSIONS,
  PERMISSION_GROUPS,
  PERMISSION_LABELS,
  ROLE_LABELS,
  VIEW_PREVIEW,
  type AllowedEmail,
  type UserRole,
} from "../../constants";

export function PermissionsModal({
  email,
  onSave,
  onClose,
  busy,
  allowPlatformRoles = false,
  allowedRoles,
}: {
  email: AllowedEmail;
  onSave: (e: AllowedEmail, perms: Record<string, boolean>, role: UserRole) => void;
  onClose: () => void;
  busy: boolean;
  allowPlatformRoles?: boolean;
  allowedRoles?: UserRole[];
}) {
  const [role, setRole] = useState<UserRole>(email.role as UserRole);
  const [perms, setPerms] = useState<Record<string, boolean>>(
    email.permissions ?? DEFAULT_PERMISSIONS[email.role as UserRole] ?? {},
  );
  const [showPreview, setShowPreview] = useState(false);

  function handleRoleChange(next: UserRole) {
    setRole(next);
    setPerms(DEFAULT_PERMISSIONS[next] ?? {});
  }

  function toggle(key: string) {
    setPerms((prev) => ({ ...prev, [key]: !prev[key] }));
  }

  function toggleGroup(keys: string[], value: boolean) {
    setPerms((prev) => {
      const next = { ...prev };
      for (const k of keys) next[k] = value;
      return next;
    });
  }

  const visibleViews = VIEW_PREVIEW.filter((v) => perms[v.permKey]);

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/40"
      onClick={onClose}
    >
      <div
        className="bg-white rounded-xl shadow-xl max-w-2xl w-full mx-4 max-h-[85vh] overflow-y-auto"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between px-5 py-3 border-b border-slate-200 sticky top-0 bg-white z-10">
          <div>
            <h3 className="text-sm font-semibold text-slate-800">Permisos — {email.email}</h3>
            <p className="text-xs text-slate-500">
              Rol actual: {ROLE_LABELS[email.role as UserRole] ?? email.role}
            </p>
          </div>
          <button onClick={onClose} className="text-slate-400 hover:text-slate-600">
            <X size={18} />
          </button>
        </div>

        <div className="px-5 py-4 space-y-4">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase tracking-wide mb-1.5">
              Rol
            </label>
            <Select value={role} onChange={(e) => handleRoleChange(e.target.value as UserRole)}>
              {(
                allowedRoles ??
                (Object.keys(ROLE_LABELS) as UserRole[]).filter(
                  (r) => allowPlatformRoles || !["developer", "superadmin"].includes(r),
                )
              ).map((r) => (
                <option key={r} value={r}>
                  {ROLE_LABELS[r]}
                </option>
              ))}
            </Select>
            {role === "worker" ? (
              <p className="text-[11px] text-slate-400 mt-1">
                Con este rol, la persona ve el Portal del Trabajador (RUT + correo), no el panel
                admin.
              </p>
            ) : (email.role as UserRole) === "worker" ? (
              <p className="text-[11px] text-amber-600 mt-1">
                Al guardar, esta cuenta deja el Portal del Trabajador y pasa a ver el panel admin
                con las vistas de abajo.
              </p>
            ) : null}
          </div>

          <div className="border border-blue-200 rounded-lg bg-blue-50/50 p-3">
            <button
              onClick={() => setShowPreview(!showPreview)}
              className="flex items-center gap-2 text-sm font-medium text-blue-700 w-full"
            >
              <Eye size={16} />
              Vista previa del menu del usuario ({visibleViews.length} vistas)
              <span className="ml-auto text-xs text-blue-500">
                {showPreview ? "Ocultar" : "Mostrar"}
              </span>
            </button>
            {showPreview && (
              <div className="mt-3 flex flex-wrap gap-1.5">
                {visibleViews.length === 0 ? (
                  <p className="text-xs text-slate-400">
                    Sin vistas asignadas. El usuario no vera ningun modulo al ingresar.
                  </p>
                ) : (
                  visibleViews.map((v) => (
                    <span
                      key={v.permKey}
                      className="inline-flex items-center gap-1 px-2 py-1 bg-white border border-slate-200 rounded-md text-xs text-slate-700"
                    >
                      <v.icon size={12} className="text-blue-500" />
                      {v.label}
                    </span>
                  ))
                )}
              </div>
            )}
          </div>

          {PERMISSION_GROUPS.map((group) => (
            <div key={group.label}>
              <div className="flex items-center justify-between mb-1.5">
                <h4 className="text-xs font-semibold text-slate-500 uppercase tracking-wide">
                  {group.label}
                </h4>
                <div className="flex gap-1">
                  <button
                    onClick={() => toggleGroup(group.keys, true)}
                    className="text-xs px-2 py-0.5 rounded text-blue-600 hover:bg-blue-50"
                  >
                    Todos
                  </button>
                  <button
                    onClick={() => toggleGroup(group.keys, false)}
                    className="text-xs px-2 py-0.5 rounded text-slate-500 hover:bg-slate-100"
                  >
                    Ninguno
                  </button>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-1.5">
                {group.keys.map((key) => (
                  <label
                    key={key}
                    className="flex items-center gap-2 px-2 py-1.5 rounded-lg hover:bg-slate-50 cursor-pointer"
                  >
                    <input
                      type="checkbox"
                      checked={!!perms[key]}
                      onChange={() => toggle(key)}
                      className="w-4 h-4 rounded border-slate-300 text-blue-600 focus:ring-blue-500"
                    />
                    <span className="text-sm text-slate-700">{PERMISSION_LABELS[key] ?? key}</span>
                  </label>
                ))}
              </div>
            </div>
          ))}
        </div>

        <div className="flex justify-end gap-2 px-5 py-3 border-t border-slate-200 sticky bottom-0 bg-white">
          <Button variant="outline" size="sm" onClick={onClose}>
            Cancelar
          </Button>
          <Button size="sm" onClick={() => onSave(email, perms, role)} disabled={busy}>
            Guardar
          </Button>
        </div>
      </div>
    </div>
  );
}
