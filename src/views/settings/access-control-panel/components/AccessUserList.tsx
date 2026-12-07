import { HardHat, KeyRound, Loader2, Lock, Mail, ShieldCheck, Trash2, XCircle } from "lucide-react";
import { Badge } from "@/components/ui";
import { ROLE_COLORS, ROLE_LABELS, type AllowedEmail, type UserRole } from "../../constants";

type AuthUser = { id: string; banned: boolean };
type UserFilter = "all" | "worker" | "staff";

export function AccessUserList({
  emails,
  visibleEmails,
  loading,
  isAdmin,
  bootstrap,
  effectiveEmail,
  authUsersMap,
  resetBusyEmail,
  filter,
  setFilter,
  onEditPermissions,
  onToggleBanWorker,
  onSetPassword,
  onResetPassword,
  onToggleActive,
  onRemove,
}: {
  emails: AllowedEmail[];
  visibleEmails: AllowedEmail[];
  loading: boolean;
  isAdmin: boolean;
  bootstrap: boolean;
  effectiveEmail: string;
  authUsersMap: Record<string, AuthUser>;
  resetBusyEmail: string | null;
  filter: UserFilter;
  setFilter: (filter: UserFilter) => void;
  onEditPermissions: (email: AllowedEmail) => void;
  onToggleBanWorker: (email: string, currentlyBanned: boolean) => void;
  onSetPassword: (email: AllowedEmail) => void;
  onResetPassword: (email: string) => void;
  onToggleActive: (email: AllowedEmail) => void;
  onRemove: (email: AllowedEmail) => void;
}) {
  return (
    <>
      {/* Filter tabs */}
      {!bootstrap && (
        <div className="flex items-center gap-1.5 flex-wrap">
          {(
            [
              { key: "all", label: "Todos", count: emails.length },
              {
                key: "staff",
                label: "Personal",
                count: emails.filter((e) => e.role !== "worker").length,
              },
              {
                key: "worker",
                label: "Trabajadores",
                count: emails.filter((e) => e.role === "worker").length,
              },
            ] as const
          ).map((tab) => (
            <button
              key={tab.key}
              onClick={() => setFilter(tab.key)}
              className={`px-3 py-1.5 text-xs font-medium rounded-lg transition-colors ${filter === tab.key ? "bg-blue-600 text-white" : "bg-slate-100 text-slate-600 hover:bg-slate-200"}`}
            >
              {tab.label} ({tab.count})
            </button>
          ))}
        </div>
      )}

      {loading ? (
        <div className="flex justify-center py-6">
          <Loader2 size={20} className="animate-spin text-slate-400" />
        </div>
      ) : visibleEmails.length === 0 ? (
        <p className="text-sm text-slate-400 text-center py-4">
          {isAdmin
            ? "No hay correos autorizados todavía."
            : "Tu correo no figura en la lista de autorizados."}
        </p>
      ) : (
        <div className="space-y-1.5">
          {visibleEmails.map((e) => {
            const isCurrentUser = e.email.trim().toLowerCase() === effectiveEmail;
            const authInfo = authUsersMap[e.email.toLowerCase()];
            return (
              <div
                key={e.id}
                className={`flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 px-3 py-2.5 rounded-lg border ${e.active ? "bg-white border-slate-200" : "bg-slate-50 border-slate-200 opacity-60"}`}
              >
                <div className="flex items-center gap-3 flex-1 min-w-0">
                  <div
                    className={`w-8 h-8 rounded-lg flex items-center justify-center shrink-0 ${ROLE_COLORS[e.role as UserRole] ?? "bg-slate-100"}`}
                  >
                    {e.role === "worker" ? (
                      <HardHat size={16} className="text-cyan-700" />
                    ) : e.role === "superadmin" ? (
                      <ShieldCheck size={16} className="text-amber-700" />
                    ) : e.role === "admin" || e.role === "developer" ? (
                      <ShieldCheck size={16} className="text-blue-700" />
                    ) : (
                      <Mail size={16} className="text-slate-500" />
                    )}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-medium text-slate-800 truncate">{e.email}</p>
                    <p className="text-xs text-slate-500">
                      <span
                        className={`inline-block px-1.5 py-0.5 rounded text-[10px] font-medium ${ROLE_COLORS[e.role as UserRole] ?? "bg-slate-100 text-slate-600"}`}
                      >
                        {ROLE_LABELS[e.role as UserRole] ?? e.role}
                      </span>
                      {isCurrentUser && " · Tú"}
                      {e.role === "worker" && e.worker_name && ` · ${e.worker_name}`}
                      {authInfo?.banned && (
                        <span className="text-red-500 font-medium"> · Bloqueado</span>
                      )}
                    </p>
                  </div>
                </div>
                {isAdmin && (
                  <div className="flex items-center gap-1 flex-wrap pl-11 sm:pl-0">
                    {e.role !== "worker" && (
                      <button
                        onClick={() => onEditPermissions(e)}
                        className="px-2 py-1 text-xs rounded-md text-slate-600 hover:bg-slate-100"
                        title="Editar permisos"
                      >
                        <Lock size={13} className="inline sm:mr-0.5" />
                        <span className="hidden sm:inline">Permisos</span>
                      </button>
                    )}
                    {authInfo && (
                      <button
                        onClick={() => onToggleBanWorker(e.email, authInfo.banned)}
                        className={`px-2 py-1 text-xs rounded-md ${authInfo.banned ? "text-emerald-600 hover:bg-emerald-50" : "text-amber-600 hover:bg-amber-50"}`}
                        title={authInfo.banned ? "Desbloquear" : "Bloquear"}
                      >
                        {authInfo.banned ? "Activar" : "Bloquear"}
                      </button>
                    )}
                    <button
                      onClick={() => onSetPassword(e)}
                      className="px-2 py-1 text-xs rounded-md text-blue-600 hover:bg-blue-50"
                      title="Cambiar contraseña directamente"
                    >
                      <KeyRound size={12} className="inline sm:mr-0.5" />
                      <span className="hidden sm:inline">Cambiar</span>
                    </button>
                    <button
                      onClick={() => onResetPassword(e.email)}
                      className="px-2 py-1 text-xs rounded-md text-slate-500 hover:bg-slate-100"
                      title="Enviar correo de recuperacion"
                      disabled={resetBusyEmail === e.email}
                    >
                      {resetBusyEmail === e.email ? (
                        <Loader2 size={12} className="animate-spin" />
                      ) : (
                        <Mail size={12} className="inline sm:mr-0.5" />
                      )}
                      <span className="hidden sm:inline">Correo</span>
                    </button>
                    <button
                      onClick={() => onToggleActive(e)}
                      className={`px-2 py-1 text-xs rounded-md ${e.active ? "text-amber-600 hover:bg-amber-50" : "text-emerald-600 hover:bg-emerald-50"}`}
                      title={e.active ? "Desactivar" : "Activar"}
                    >
                      {e.active ? "Desactivar" : "Activar"}
                    </button>
                    <button
                      onClick={() => onRemove(e)}
                      className="p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600 rounded"
                      title="Eliminar"
                    >
                      <Trash2 size={15} />
                    </button>
                  </div>
                )}
                {!isAdmin && (
                  <Badge
                    className={`${e.active ? "bg-emerald-50 text-emerald-700 border-emerald-200" : "bg-slate-100 text-slate-500 border-slate-200"} self-start sm:self-auto`}
                  >
                    {e.active ? "Activo" : "Inactivo"}
                  </Badge>
                )}
              </div>
            );
          })}
        </div>
      )}

      {!bootstrap && isAdmin && (
        <div className="flex items-center gap-4 pt-2 border-t border-slate-100 text-xs text-slate-500 flex-wrap">
          {(Object.keys(ROLE_LABELS) as UserRole[]).map((r) => (
            <span key={r} className="flex items-center gap-1">
              <span
                className={`inline-block w-2 h-2 rounded-full ${ROLE_COLORS[r].split(" ")[0]}`}
              />
              {emails.filter((e) => e.role === r && e.active).length} {ROLE_LABELS[r].toLowerCase()}
              (s)
            </span>
          ))}
          <span className="flex items-center gap-1">
            <XCircle size={13} className="text-slate-400" />{" "}
            {emails.filter((e) => !e.active).length} inactivo(s)
          </span>
        </div>
      )}
    </>
  );
}
