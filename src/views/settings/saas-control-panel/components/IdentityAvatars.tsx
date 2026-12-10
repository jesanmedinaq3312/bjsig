import { useState } from "react";
import { isFirstPartyImageUrl } from "@/components/IdentityAvatar";
import type { TenantBranding, TenantOverview } from "../types";

export function CompanyIdentityAvatar({
  name,
  logoUrl,
  size = 48,
}: {
  name: string;
  logoUrl?: string | null;
  size?: number;
}) {
  const [failed, setFailed] = useState(false);
  const logo = isFirstPartyImageUrl(logoUrl) ? logoUrl!.trim() : null;
  const initials =
    name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((word) => word[0])
      .join("")
      .toUpperCase() || "E";
  return (
    <div
      className="flex shrink-0 items-center justify-center overflow-hidden rounded-xl border border-blue-100 bg-gradient-to-br from-blue-600 to-cyan-500 font-black text-white shadow-sm"
      style={{ width: size, height: size }}
    >
      {logo && !failed ? (
        <img
          src={logo}
          alt={`Avatar de ${name}`}
          className="h-full w-full object-cover bg-white"
          onError={() => setFailed(true)}
        />
      ) : (
        <span className="text-xs tracking-tight">{initials}</span>
      )}
    </div>
  );
}

export function TenantAvatar({
  tenant,
  branding,
  size = 48,
}: {
  tenant: TenantOverview;
  branding: TenantBranding[];
  size?: number;
}) {
  return (
    <CompanyIdentityAvatar
      name={tenant.tenant_name}
      logoUrl={branding.find((item) => item.tenant_id === tenant.tenant_id)?.logo_url}
      size={size}
    />
  );
}
