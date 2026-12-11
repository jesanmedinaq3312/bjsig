import type { TenantBranding } from "../types";
import { getBrandingPreviewColor } from "../lib/formatters";
import { CompanyIdentityAvatar } from "./IdentityAvatars";

type BrandingPanelPreviewProps = {
  branding: TenantBranding;
  navigationLayout: "sidebar" | "bottom";
  navigationOpacity: number;
};

const PREVIEW_NAVIGATION_ITEMS = ["Dashboard", "Trabajadores", "Configuración"] as const;

export function BrandingPanelPreview({
  branding,
  navigationLayout,
  navigationOpacity,
}: BrandingPanelPreviewProps) {
  const displayName = branding.company_name || branding.tenant_name;
  const accentColor = getBrandingPreviewColor(branding.color_theme);
  const navigationStyle = { backgroundColor: `rgba(15, 23, 42, ${navigationOpacity})` };

  return (
    <div className="mt-4 rounded-xl border border-slate-200 bg-slate-50 p-3">
      <div className="mb-2 flex items-center justify-between gap-2">
        <h4 className="text-xs font-bold text-slate-700">Vista previa del panel</h4>
        <span className="text-[10px] text-slate-500">Se actualiza al editar</span>
      </div>
      <div className="flex min-h-36 flex-col overflow-hidden rounded-lg border border-slate-200 bg-white">
        {navigationLayout === "sidebar" ? (
          <div className="flex min-h-36">
            <div
              className="w-[42%] shrink-0 border-r border-white/10 p-2 text-white"
              style={navigationStyle}
            >
              <div className="mb-3 flex min-w-0 items-center gap-1.5">
                <CompanyIdentityAvatar name={displayName} logoUrl={branding.logo_url} size={24} />
                <span className="truncate text-[10px] font-bold">{displayName}</span>
              </div>
              {PREVIEW_NAVIGATION_ITEMS.map((label, index) => (
                <div
                  key={label}
                  className="mb-1 truncate rounded-md px-2 py-1.5 text-[10px]"
                  style={
                    index === 0
                      ? { backgroundColor: accentColor, color: "#fff" }
                      : { color: "#cbd5e1" }
                  }
                >
                  {label}
                </div>
              ))}
            </div>
            <div className="min-w-0 flex-1 p-3">
              <p className="truncate text-[10px] text-slate-500">{displayName}</p>
              <p className="mt-2 text-xs font-bold text-slate-800">Panel de empresa</p>
              <div
                className="mt-3 inline-flex rounded-md px-2.5 py-1 text-[10px] font-semibold text-white"
                style={{ backgroundColor: accentColor }}
              >
                Acción principal
              </div>
            </div>
          </div>
        ) : (
          <>
            <div className="min-h-24 flex-1 p-3">
              <div className="flex items-center gap-1.5">
                <CompanyIdentityAvatar name={displayName} logoUrl={branding.logo_url} size={24} />
                <span className="truncate text-[10px] text-slate-500">{displayName}</span>
              </div>
              <p className="mt-2 text-xs font-bold text-slate-800">Panel de empresa</p>
            </div>
            <nav
              aria-label="Vista previa del bottom navbar"
              className="flex h-12 items-center justify-around border-t border-white/10 text-[9px] text-slate-200"
              style={navigationStyle}
            >
              {PREVIEW_NAVIGATION_ITEMS.map((label, index) => (
                <span
                  key={label}
                  className="rounded px-2 py-1"
                  style={index === 0 ? { backgroundColor: accentColor, color: "#fff" } : undefined}
                >
                  {label}
                </span>
              ))}
            </nav>
          </>
        )}
      </div>
    </div>
  );
}
