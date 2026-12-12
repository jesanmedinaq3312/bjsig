import { IdentityAvatar } from "@/components/IdentityAvatar";

type CompanyLogoProps = {
  src?: string | null;
  alt: string;
  className?: string;
  fallbackClassName?: string;
  showProviderFallback?: boolean;
};

export function CompanyLogo({
  src,
  alt,
  className = "h-10 w-auto max-w-[220px]",
  fallbackClassName = "h-10 w-10",
  showProviderFallback = false,
}: CompanyLogoProps) {
  const companyName = alt.replace(/\s+logo\s*$/i, "").trim() || "Empresa";
  if (!src?.trim() && showProviderFallback) {
    return (
      <img
        src="/brand/bj-servicios-informaticos.webp"
        alt="BJ Servicios Informáticos SpA"
        className={`${className} rounded-xl border border-slate-200 bg-white object-contain`}
      />
    );
  }

  return (
    <IdentityAvatar
      name={companyName}
      seed={companyName}
      photoUrl={src}
      className={src ? className : fallbackClassName}
      rounded="rounded-xl"
      alt={alt}
      size={96}
    />
  );
}
