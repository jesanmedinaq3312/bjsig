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
  const [idleSway, setIdleSway] = useState(false);
  const frameRef = useRef<HTMLSpanElement>(null);

  useEffect(() => {
    const desktopMotion = window.matchMedia?.(
      "(hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference)",
    );
    if (!desktopMotion) return;
    const updateIdleSway = () => setIdleSway(desktopMotion.matches);
    updateIdleSway();
    desktopMotion.addEventListener("change", updateIdleSway);
    return () => desktopMotion.removeEventListener("change", updateIdleSway);
  }, []);

  useEffect(() => {
    const frame = frameRef.current;
    if (!interactive || !frame) return;
    const media = window.matchMedia?.("(prefers-reduced-motion: reduce)");
    let animationFrame = 0;
    const reset = () => {
      frame.style.setProperty("--parallax-x", "0");
      frame.style.setProperty("--parallax-y", "0");
    };
    const move = (event: PointerEvent) => {
      if (media?.matches) return;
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
      if (media?.matches || animationFrame) return;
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
      if (media?.matches) reset();
    };
    frame.addEventListener("pointermove", move);
    frame.addEventListener("pointerleave", reset);
    window.addEventListener("scroll", scroll, { passive: true });
    media?.addEventListener("change", preferenceChanged);
    return () => {
      window.cancelAnimationFrame(animationFrame);
      frame.removeEventListener("pointermove", move);
      frame.removeEventListener("pointerleave", reset);
      window.removeEventListener("scroll", scroll);
      media?.removeEventListener("change", preferenceChanged);
    };
  }, [interactive]);

  useEffect(() => {
    const reduceMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)");
    let cancelled = false;
    const start = () => {
      void loadDefinition().then(() => {
        if (
          !cancelled &&
          !reduceMotion?.matches &&
          window.customElements?.get("img-auto-parallax")
        ) {
          setEnabled(true);
        }
      });
    };

    const preferenceChanged = () => {
      if (reduceMotion?.matches) setEnabled(false);
      else start();
    };
    reduceMotion?.addEventListener("change", preferenceChanged);
    const timeoutId = globalThis.setTimeout(() => {
      if (!reduceMotion?.matches) start();
    }, 350);
    return () => {
      cancelled = true;
      globalThis.clearTimeout(timeoutId);
      reduceMotion?.removeEventListener("change", preferenceChanged);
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
                idle: idleSway ? "sway" : "none",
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
