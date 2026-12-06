import { createElement, useEffect, useRef, useState } from "react";
import type { ImgHTMLAttributes } from "react";

let definitionPromise: Promise<unknown> | undefined;

function loadDefinition() {
  if (!definitionPromise) {
    definitionPromise = import("img-auto-parallax/define").catch(() => undefined);
  }
  return definitionPromise;
}

type ParallaxImageProps = Omit<ImgHTMLAttributes<HTMLImageElement>, "srcSet"> & {
  srcSet?: string;
  srcDepth?: string;
  interactive?: boolean;
};

export function ParallaxImage({
  srcSet,
  srcDepth,
  className,
  interactive = false,
  ...props
}: ParallaxImageProps) {
  const [enabled, setEnabled] = useState(false);
  const frameRef = useRef<HTMLSpanElement>(null);

  useEffect(() => {
    const frame = frameRef.current;
    const desktopMotion = window.matchMedia?.(
      "(hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference)",
    );
    if (!interactive || !frame || !desktopMotion?.matches) return;
    let animationFrame = 0;
    const reset = () => {
      frame.style.setProperty("--parallax-x", "0");
      frame.style.setProperty("--parallax-y", "0");
    };
    const move = (event: PointerEvent) => {
      if (!desktopMotion.matches) return;
      const bounds = frame.getBoundingClientRect();
      if (!bounds.width || !bounds.height) return;
      frame.style.setProperty(
        "--parallax-x",
        String(Math.max(-1, Math.min(1, ((event.clientX - bounds.left) / bounds.width) * 2 - 1))),
      );
      frame.style.setProperty(
        "--parallax-y",
        String(Math.max(-1, Math.min(1, ((event.clientY - bounds.top) / bounds.height) * 2 - 1))),
      );
    };
    const scroll = () => {
      if (!desktopMotion.matches || animationFrame) return;
      animationFrame = window.requestAnimationFrame(() => {
        animationFrame = 0;
        const bounds = frame.getBoundingClientRect();
        if (bounds.bottom < 0 || bounds.top > window.innerHeight) return;
        const offset = Math.max(
          -1,
          Math.min(
            1,
            (window.innerHeight / 2 - bounds.top - bounds.height / 2) / window.innerHeight,
          ),
        );
        frame.style.setProperty("--parallax-y", String(offset));
      });
    };
    const preferenceChanged = () => {
      if (!desktopMotion.matches) reset();
    };
    frame.addEventListener("pointermove", move);
    frame.addEventListener("pointerleave", reset);
    window.addEventListener("scroll", scroll, { passive: true });
    desktopMotion.addEventListener("change", preferenceChanged);
    return () => {
      window.cancelAnimationFrame(animationFrame);
      frame.removeEventListener("pointermove", move);
      frame.removeEventListener("pointerleave", reset);
      window.removeEventListener("scroll", scroll);
      desktopMotion.removeEventListener("change", preferenceChanged);
    };
  }, [interactive]);

  useEffect(() => {
    const desktopMotion = window.matchMedia?.(
      "(hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference)",
    );
    if (!desktopMotion) return;
    let cancelled = false;
    const start = () => {
      if (!desktopMotion.matches) return;
      void loadDefinition().then(() => {
        if (
          !cancelled &&
          desktopMotion.matches &&
          window.customElements?.get("img-auto-parallax")
        ) {
          setEnabled(true);
        }
      });
    };

    const preferenceChanged = () => {
      if (!desktopMotion.matches) setEnabled(false);
      else start();
    };
    desktopMotion.addEventListener("change", preferenceChanged);
    const timeoutId = globalThis.setTimeout(() => {
      start();
    }, 350);
    return () => {
      cancelled = true;
      globalThis.clearTimeout(timeoutId);
      desktopMotion.removeEventListener("change", preferenceChanged);
    };
  }, []);

  const mediaClass = "absolute inset-0 h-full w-full object-cover";

  return (
    <span
      ref={frameRef}
      className={`public-parallax-frame ${interactive ? "public-parallax-interactive" : ""} ${className ?? ""}`}
    >
      {!enabled ? (
        <img {...props} srcSet={srcSet} className={mediaClass} />
      ) : (
        createElement("img-auto-parallax", {
          ...props,
          ...(srcSet ? { srcset: srcSet } : {}),
          ...(srcDepth ? { "src-depth": srcDepth } : {}),
          ...(interactive
            ? {
                trigger: "both",
                idle: "sway",
                strength: 0.025,
                smoothing: 180,
                model: "fastdepth",
              }
            : {}),
          class: mediaClass,
          style: { ...props.style, width: "100%", height: "100%" },
        })
      )}
    </span>
  );
}
