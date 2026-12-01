import { createElement, useEffect, useState } from "react";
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
};

export function ParallaxImage({ srcSet, srcDepth, className, ...props }: ParallaxImageProps) {
  const [enabled, setEnabled] = useState(false);

  useEffect(() => {
    const reduceMotion = window.matchMedia?.("(prefers-reduced-motion: reduce)");
    if (reduceMotion?.matches) return;

    let cancelled = false;
    const start = () => {
      void loadDefinition().then(() => {
        if (!cancelled && window.customElements?.get("img-auto-parallax")) {
          setEnabled(true);
        }
      });
    };

    const timeoutId = globalThis.setTimeout(start, 350);
    return () => {
      cancelled = true;
      globalThis.clearTimeout(timeoutId);
    };
  }, []);

  const mediaClass = "absolute inset-0 h-full w-full object-cover";

  return (
    <span className={`public-parallax-frame ${className ?? ""}`}>
      {!enabled ? (
        <img {...props} srcSet={srcSet} className={mediaClass} />
      ) : (
        createElement("img-auto-parallax", {
          ...props,
          ...(srcSet ? { srcset: srcSet } : {}),
          ...(srcDepth ? { "src-depth": srcDepth } : {}),
          class: mediaClass,
          style: { ...props.style, width: "100%", height: "100%" },
        })
      )}
    </span>
  );
}
