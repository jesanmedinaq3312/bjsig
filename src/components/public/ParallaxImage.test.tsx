import { render, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ParallaxImage } from "./ParallaxImage";

vi.mock("img-auto-parallax/define", () => ({}));

function mockMedia(desktopMotion: boolean) {
  Object.defineProperty(window, "matchMedia", {
    configurable: true,
    value: vi.fn().mockImplementation((query: string) => ({
      matches: query.includes("pointer: fine") ? desktopMotion : false,
      media: query,
      addEventListener: vi.fn(),
      removeEventListener: vi.fn(),
    })),
  });
}

describe("ParallaxImage", () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("desactiva el balanceo automático infinito en pantallas táctiles", async () => {
    mockMedia(false);
    if (!window.customElements.get("img-auto-parallax")) {
      window.customElements.define("img-auto-parallax", class extends HTMLElement {});
    }

    const { container } = render(
      <ParallaxImage interactive src="/trabajador.webp" alt="Trabajador en terreno" />,
    );

    await waitFor(() => {
      expect(container.querySelector("img-auto-parallax")).toHaveAttribute("idle", "none");
    });
  });

  it("mantiene el balanceo automático solo en computador con movimiento permitido", async () => {
    mockMedia(true);
    if (!window.customElements.get("img-auto-parallax")) {
      window.customElements.define("img-auto-parallax", class extends HTMLElement {});
    }

    const { container } = render(
      <ParallaxImage interactive src="/oficina.webp" alt="Equipo en oficina" />,
    );

    await waitFor(() => {
      expect(container.querySelector("img-auto-parallax")).toHaveAttribute("idle", "sway");
    });
  });
});
