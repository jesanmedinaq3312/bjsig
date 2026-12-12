import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import {
  Outlet,
  Link,
  createRootRouteWithContext,
  useRouter,
  HeadContent,
  Scripts,
  type ErrorComponentProps,
} from "@tanstack/react-router";
import { useEffect, type ReactNode } from "react";

import appCss from "../styles.css?url";
import { reportLovableError } from "../lib/lovable-error-reporting";
import {
  ErrorComponent,
  NotFoundComponent,
  RootComponent,
  RootShell,
} from "@/components/routes/RootRouteComponents";

export const Route = createRootRouteWithContext<{ queryClient: QueryClient }>()({
  head: () => ({
    meta: [
      { charSet: "utf-8" },
      { name: "viewport", content: "width=device-width, initial-scale=1" },
      { title: "BJSIGAPP · Gestión integrada empresarial" },
      {
        name: "description",
        content:
          "Plataforma de gestión empresarial multisucursal para ordenar personas, operaciones, seguridad y cumplimiento.",
      },
      { name: "author", content: "BJSIGAPP" },
      {
        property: "og:title",
        content: "BJSIGAPP · Gestión integrada empresarial",
      },
      {
        property: "og:description",
        content:
          "Ordena personas, turnos, prevención y procesos de todas tus sucursales desde una plataforma empresarial.",
      },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary" },
    ],
    links: [
      {
        rel: "stylesheet",
        href: appCss,
      },
      { rel: "icon", href: "/favicon.ico", type: "image/x-icon" },
      { rel: "apple-touch-icon", href: "/icons/icon-192.png" },
    ],
  }),
  shellComponent: RootShell,
  component: RootComponent,
  notFoundComponent: NotFoundComponent,
  errorComponent: ErrorComponent,
});
