import { createFileRoute } from "@tanstack/react-router";
import { CookiesPolicy } from "@/components/routes/CookiesPolicy";

export const Route = createFileRoute("/cookies")({
  head: () => ({
    meta: [
      { title: "Política de cookies y almacenamiento local | BJSIGAPP" },
      {
        name: "description",
        content:
          "Uso de almacenamiento local necesario y preferencias de BJSIGAPP, proveedores técnicos y controles de privacidad.",
      },
      { property: "og:title", content: "Política de cookies y almacenamiento local | BJSIGAPP" },
      {
        property: "og:description",
        content:
          "Almacenamiento local, conexiones técnicas, consentimiento y derechos bajo la Ley 21.719.",
      },
      { property: "og:type", content: "article" },
      { name: "twitter:card", content: "summary" },
    ],
  }),
  component: CookiesPolicy,
});
