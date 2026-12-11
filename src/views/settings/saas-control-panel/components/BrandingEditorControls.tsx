import { CheckCircle2, Loader2 } from "lucide-react";
import { Button } from "@/components/ui";
import { BrandingPanelPreview } from "./BrandingPanelPreview";
import { CompanyIdentityAvatar } from "./IdentityAvatars";
import type { TenantBranding, TenantOverview } from "../types";
import { getBrandingPreviewColor } from "../lib/formatters";

type BrandingRowsUpdater = (rows: TenantBranding[]) => TenantBranding[];

interface BrandingEditorControlsProps {
  selectedBranding: TenantBranding | null;
  tenants: TenantOverview[];
  brandingSaving: boolean;
  setBranding: (updater: BrandingRowsUpdater) => void;
  onSetTenantLandingEnabled: (tenant: TenantOverview, enabled: boolean) => Promise<void>;
  onSaveBranding: () => Promise<void>;
}

export function BrandingEditorControls({
  selectedBranding,
  tenants,
  brandingSaving,
  setBranding,
  onSetTenantLandingEnabled,
  onSaveBranding,
}: BrandingEditorControlsProps) {
  const navigationOpacity = Number(
    selectedBranding?.visual_assets.navigation?.opacity ?? selectedBranding?.glass_opacity ?? 0.8,
  );
  const safeNavigationOpacity = Number.isFinite(navigationOpacity) ? navigationOpacity : 0.8;
  const navigationLayout = selectedBranding?.visual_assets.navigation?.layout ?? "sidebar";

  if (!selectedBranding) {
    return (
      <div className="flex min-h-64 items-center justify-center rounded-3xl border border-dashed border-slate-300 bg-white text-sm text-slate-500">
        No hay empresas con identidad visual disponible.
      </div>
    );
  }

  return (
    <div className="rounded-3xl border border-slate-200 bg-white p-5 shadow-sm">
      <div className="flex items-center gap-3">
        <CompanyIdentityAvatar
          name={selectedBranding.tenant_name}
          logoUrl={selectedBranding.logo_url}
          size={56}
        />
        <div>
          <h3 className="text-base font-black text-slate-900">{selectedBranding.tenant_name}</h3>
          <p className="text-xs text-slate-500">Logo, paleta y nombre aplicados a su panel</p>
        </div>
      </div>
      <BrandingPanelPreview
        branding={selectedBranding}
        navigationLayout={navigationLayout}
        navigationOpacity={safeNavigationOpacity}
      />
      <div className="mt-5 space-y-3">
        <label className="block text-xs font-bold text-slate-700">
          Nombre visible
          <input
            value={selectedBranding.company_name}
            onChange={(e) =>
              setBranding((rows) =>
                rows.map((row) =>
                  row.tenant_id === selectedBranding.tenant_id
                    ? { ...row, company_name: e.target.value }
                    : row,
                ),
              )
            }
            className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm"
          />
        </label>
        <label className="block text-xs font-bold text-slate-700">
          URL del logo
          <input
            value={selectedBranding.logo_url}
            onChange={(e) =>
              setBranding((rows) =>
                rows.map((row) =>
                  row.tenant_id === selectedBranding.tenant_id
                    ? { ...row, logo_url: e.target.value }
                    : row,
                ),
              )
            }
            placeholder="https://..."
            className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm"
          />
        </label>
        <div className="rounded-2xl border border-blue-100 bg-blue-50/50 p-4">
          <div className="mb-3">
            <h4 className="text-xs font-black text-slate-800">Recursos visuales</h4>
            <p className="mt-1 text-[11px] font-normal leading-5 text-slate-500">
              Enlaza imágenes públicas por componente. Se guardan por empresa y se aplican al entrar
              a su panel.
            </p>
          </div>
          {(
            [
              ["favicon_url", "Favicon", "https://.../favicon.png"],
              ["header_image_url", "Imagen del header", "https://.../header.jpg"],
              ["hero_image_url", "Imagen del hero", "https://.../hero.jpg"],
            ] as const
          ).map(([key, label, placeholder]) => (
            <label key={key} className="mb-3 block text-xs font-bold text-slate-700 last:mb-0">
              {label}
              <input
                type="url"
                value={selectedBranding.visual_assets?.[key] ?? ""}
                onChange={(e) =>
                  setBranding((rows) =>
                    rows.map((row) =>
                      row.tenant_id === selectedBranding.tenant_id
                        ? {
                            ...row,
                            visual_assets: {
                              ...(row.visual_assets ?? {}),
                              [key]: e.target.value,
                            },
                          }
                        : row,
                    ),
                  )
                }
                placeholder={placeholder}
                className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2 text-sm"
              />
            </label>
          ))}
          <label className="mt-3 block text-xs font-bold text-slate-700">
            Opacidad de imagen hero
            <div className="mt-1 flex items-center gap-3">
              <input
                type="range"
                min="0"
                max="1"
                step="0.05"
                value={selectedBranding.visual_assets?.hero_opacity ?? 0.8}
                onChange={(e) =>
                  setBranding((rows) =>
                    rows.map((row) =>
                      row.tenant_id === selectedBranding.tenant_id
                        ? {
                            ...row,
                            visual_assets: {
                              ...(row.visual_assets ?? {}),
                              hero_opacity: Number(e.target.value),
                            },
                          }
                        : row,
                    ),
                  )
                }
                className="min-w-0 flex-1 accent-blue-600"
              />
              <span className="w-10 text-right font-mono text-[11px] text-slate-500">
                {Math.round((selectedBranding.visual_assets?.hero_opacity ?? 0.8) * 100)}%
              </span>
            </div>
          </label>
        </div>
        <label className="block text-xs font-bold text-slate-700">
          Paleta de color
          <select
            value={selectedBranding.color_theme}
            onChange={(e) =>
              setBranding((rows) =>
                rows.map((row) =>
                  row.tenant_id === selectedBranding.tenant_id
                    ? { ...row, color_theme: e.target.value }
                    : row,
                ),
              )
            }
            className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm"
          >
            <option value="blue">Azul</option>
            <option value="cyan">Cian</option>
            <option value="indigo">Índigo</option>
            <option value="amber">Ámbar</option>
            <option value="orange">Naranja</option>
            <option value="emerald">Esmeralda</option>
            <option value="violet">Violeta</option>
            <option value="green">Verde</option>
            <option value="rose">Rosa</option>
          </select>
        </label>
        <label className="block text-xs font-bold text-slate-700">
          Color primario personalizado
          <div className="mt-1 flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-3 py-2">
            <input
              type="color"
              value={
                selectedBranding.color_theme.startsWith("#")
                  ? selectedBranding.color_theme
                  : "#2563eb"
              }
              onChange={(e) =>
                setBranding((rows) =>
                  rows.map((row) =>
                    row.tenant_id === selectedBranding.tenant_id
                      ? { ...row, color_theme: e.target.value }
                      : row,
                  ),
                )
              }
              className="h-9 w-12 cursor-pointer rounded-lg border-0 bg-transparent p-0"
              aria-label="Elegir color primario"
            />
            <span className="font-mono text-xs text-slate-500">
              {selectedBranding.color_theme.startsWith("#")
                ? selectedBranding.color_theme
                : "Preset " + selectedBranding.color_theme}
            </span>
          </div>
        </label>
        <div className="rounded-2xl border border-blue-100 bg-blue-50/50 p-4">
          <h4 className="text-xs font-black text-slate-800">Navegación del panel</h4>
          <p className="mt-1 text-[11px] leading-5 text-slate-500">
            Elige el menú para esta empresa y ajusta su transparencia. El bottom navbar aparece
            abajo en móvil y escritorio.
          </p>
          <label className="mt-3 block text-xs font-bold text-slate-700">
            Diseño del menú
            <select
              value={navigationLayout}
              onChange={(e) =>
                setBranding((rows) =>
                  rows.map((row) =>
                    row.tenant_id === selectedBranding.tenant_id
                      ? {
                          ...row,
                          visual_assets: {
                            ...(row.visual_assets ?? {}),
                            navigation: {
                              ...(row.visual_assets?.navigation ?? {}),
                              layout: e.target.value as "sidebar" | "bottom",
                            },
                          },
                        }
                      : row,
                  ),
                )
              }
              className="mt-1 w-full rounded-xl border border-slate-200 bg-white px-3 py-2 text-sm"
            >
              <option value="sidebar">Sidebar lateral</option>
              <option value="bottom">Bottom navbar</option>
            </select>
          </label>
          <label className="mt-3 block text-xs font-bold text-slate-700">
            Opacidad de navegación
            <div className="mt-1 flex items-center gap-3">
              <input
                type="range"
                min="0.4"
                max="1"
                step="0.05"
                value={safeNavigationOpacity}
                onChange={(e) =>
                  setBranding((rows) =>
                    rows.map((row) =>
                      row.tenant_id === selectedBranding.tenant_id
                        ? {
                            ...row,
                            visual_assets: {
                              ...(row.visual_assets ?? {}),
                              navigation: {
                                ...(row.visual_assets?.navigation ?? {}),
                                opacity: Number(e.target.value),
                              },
                            },
                          }
                        : row,
                    ),
                  )
                }
                className="min-w-0 flex-1 accent-blue-600"
              />
              <span className="w-10 text-right font-mono text-[11px] text-slate-500">
                {Math.round(safeNavigationOpacity * 100)}%
              </span>
            </div>
          </label>
          <div
            className="mt-3 rounded-lg px-3 py-2 text-[10px] font-semibold text-white"
            style={{
              backgroundColor: `rgba(15, 23, 42, ${safeNavigationOpacity})`,
              borderLeft: `4px solid ${getBrandingPreviewColor(selectedBranding.color_theme)}`,
            }}
          >
            Vista rápida de la barra · {Math.round(safeNavigationOpacity * 100)}% opacidad
          </div>
        </div>
        <label className="block text-xs font-bold text-slate-700">
          Opacidad visual
          <input
            type="number"
            min="0.4"
            max="1"
            step="0.05"
            value={selectedBranding.glass_opacity}
            onChange={(e) =>
              setBranding((rows) =>
                rows.map((row) =>
                  row.tenant_id === selectedBranding.tenant_id
                    ? { ...row, glass_opacity: e.target.value }
                    : row,
                ),
              )
            }
            className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm"
          />
        </label>
        <label className="flex items-center justify-between gap-3 rounded-xl border border-slate-200 bg-slate-50 px-3 py-3 text-xs font-bold text-slate-700">
          <span>
            <span className="block">Landing de la empresa</span>
            <span className="mt-0.5 block font-normal text-slate-400">
              Controla si esta identidad puede mostrar la landing pública.
            </span>
          </span>
          <input
            type="checkbox"
            checked={selectedBranding.landing_enabled ?? true}
            onChange={(e) => {
              const tenant = tenants.find((item) => item.tenant_id === selectedBranding.tenant_id);
              if (tenant) void onSetTenantLandingEnabled(tenant, e.target.checked);
            }}
            className="h-5 w-5 accent-blue-600"
          />
        </label>
        <label className="block text-xs font-bold text-slate-700">
          Texto del botón de la landing
          <input
            value={selectedBranding.landing_cta_label || "Solicitar una demo"}
            onChange={(e) =>
              setBranding((rows) =>
                rows.map((row) =>
                  row.tenant_id === selectedBranding.tenant_id
                    ? { ...row, landing_cta_label: e.target.value }
                    : row,
                ),
              )
            }
            maxLength={100}
            className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm"
          />
        </label>
        <Button onClick={() => void onSaveBranding()} disabled={brandingSaving}>
          {brandingSaving ? (
            <Loader2 size={14} className="animate-spin" />
          ) : (
            <CheckCircle2 size={14} />
          )}{" "}
          Guardar identidad visual
        </Button>
      </div>
    </div>
  );
}
