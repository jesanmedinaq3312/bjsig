import { render, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ParallaxImage } from "./ParallaxImage";

const { defineParallax } = vi.hoisted(() => ({ defineParallax: vi.fn() }));

vi.mock("img-auto-parallax/define", () => {
  defineParallax();
  return {};
});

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
    defineParallax.mockClear();
  });

  it("mantiene la imagen nativa y no monta parallax en pantallas táctiles", async () => {
    mockMedia(false);

    const { container } = render(
      <ParallaxImage interactive src="/trabajador.webp" alt="Trabajador en terreno" />,
    );
    const image = container.querySelector("img");

    await new Promise((resolve) => globalThis.setTimeout(resolve, 400));
    expect(container.querySelector("img")).toBe(image);
    expect(image).toHaveAttribute("src", "/trabajador.webp");
    expect(container.querySelector("img-auto-parallax")).toBeNull();
    expect(defineParallax).not.toHaveBeenCalled();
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
    expect(defineParallax).toHaveBeenCalledTimes(1);
  });
});
