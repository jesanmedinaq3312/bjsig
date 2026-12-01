import promoAttendance from "@/assets/promo-attendance.webp";
import promoCompliance from "@/assets/promo-compliance.webp";
import promoInsights from "@/assets/promo-insights.webp";
import promoPlatform from "@/assets/promo-platform.webp";
import promoWorker from "@/assets/promo-worker.webp";
import prevencionImg from "@/assets/landing-prevencion.webp";
import rrhhOficina from "@/assets/landing-rrhh-oficina.webp";
import trabajadorTerreno from "@/assets/landing-trabajador-terreno.webp";
import prevencionImgSm from "@/assets/landing-prevencion-sm.webp";
import rrhhOficinaSm from "@/assets/landing-rrhh-oficina-sm.webp";
import trabajadorTerrenoSm from "@/assets/landing-trabajador-terreno-sm.webp";

export type PublicVisual = {
  src: string;
  srcSet?: string;
  alt: string;
  eyebrow: string;
  caption: string;
};

const visuals = {
  platform: {
    src: promoPlatform,
    alt: "Equipo de gestión revisando una plataforma multiempresa con indicadores y permisos",
    eyebrow: "Control multiempresa",
    caption: "Una vista para conectar organizaciones, módulos y permisos sin perder el contexto.",
  },
  people: {
    src: rrhhOficina,
    srcSet: `${rrhhOficinaSm} 640w, ${rrhhOficina} 1280w`,
    alt: "Equipo de recursos humanos revisando la planificación de personas en una oficina",
    eyebrow: "Personas y RR. HH.",
    caption: "La información de cada persona queda relacionada con su empresa y sus procesos.",
  },
  attendance: {
    src: promoAttendance,
    alt: "Supervisora consultando asistencia y turnos de un equipo desde una pantalla",
    eyebrow: "Asistencia y turnos",
    caption: "Planifica jornadas y consulta asistencia en una operación más ordenada.",
  },
  prevention: {
    src: prevencionImg,
    srcSet: `${prevencionImgSm} 640w, ${prevencionImg} 1280w`,
    alt: "Encargada de prevención realizando una charla de seguridad con su equipo",
    eyebrow: "Prevención y terreno",
    caption: "Del registro de terreno al seguimiento de incidentes y acciones.",
  },
  compliance: {
    src: promoCompliance,
    alt: "Persona revisando documentos y controles de cumplimiento en un entorno digital",
    eyebrow: "Documentos y cumplimiento",
    caption: "Organiza antecedentes, protocolos y trazabilidad para los equipos autorizados.",
  },
  worker: {
    src: promoWorker,
    alt: "Trabajador usando su teléfono para consultar información de su empresa en terreno",
    eyebrow: "Portal del trabajador",
    caption: "Cada colaborador consulta documentos, turnos, capacitaciones y solicitudes.",
  },
  insights: {
    src: promoInsights,
    alt: "Panel de indicadores empresariales con gráficos de operación y seguimiento",
    eyebrow: "Indicadores y reportes",
    caption: "Convierte actividad y pendientes en señales útiles para tomar decisiones.",
  },
  field: {
    src: trabajadorTerreno,
    srcSet: `${trabajadorTerrenoSm} 640w, ${trabajadorTerreno} 1280w`,
    alt: "Trabajador en terreno registrando su asistencia desde un teléfono móvil",
    eyebrow: "Operación conectada",
    caption: "La gestión acompaña a los equipos donde ocurre el trabajo.",
  },
} satisfies Record<string, PublicVisual>;

const moduleVisualKey: Record<string, keyof typeof visuals> = {
  "plataforma-multiempresa": "platform",
  "recursos-humanos": "people",
  "asistencia-y-turnos": "attendance",
  "prevencion-de-riesgos": "prevention",
  "epp-e-inventario": "prevention",
  capacitaciones: "people",
  "portal-del-trabajador": "worker",
  "documentos-y-cumplimiento": "compliance",
  "canal-de-denuncias": "compliance",
  "ley-karin": "compliance",
  "solicitudes-y-comunicaciones": "worker",
  "finanzas-y-proveedores": "platform",
  "indicadores-y-reportes": "insights",
  "auditoria-y-trazabilidad": "insights",
};

export const publicAreaVisuals = {
  personas: visuals.attendance,
  terreno: visuals.platform,
  documentos: visuals.compliance,
  gestion: visuals.insights,
} satisfies Record<string, PublicVisual>;

export function getPublicModuleVisual(slug: string): PublicVisual {
  return visuals[moduleVisualKey[slug] ?? "platform"];
}

export const publicVisuals = visuals;
