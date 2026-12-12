import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { CompanyLogo } from "@/components/CompanyLogo";

describe("CompanyLogo", () => {
  it("uses the BJ provider logo when requested and no tenant logo exists", () => {
    const markup = renderToStaticMarkup(<CompanyLogo alt="Empresa Logo" showProviderFallback />);

    expect(markup).toContain('src="/brand/bj-servicios-informaticos.webp"');
    expect(markup).toContain('alt="BJ Servicios Informáticos SpA"');
  });

  it("keeps the initials fallback when the provider mark was not requested", () => {
    const markup = renderToStaticMarkup(<CompanyLogo alt="Empresa Logo" />);

    expect(markup).toContain('role="img"');
    expect(markup).toContain("E");
  });
});
