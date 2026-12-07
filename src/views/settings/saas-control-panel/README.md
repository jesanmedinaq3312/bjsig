# SaaSControlPanel

Estructura de trabajo para modularizar `../SaaSControlPanel.tsx` por responsabilidad.

```text
saas-control-panel/
├── components/  # Secciones visuales y modales del panel SaaS.
├── hooks/       # Carga de datos y acciones de dominio.
├── lib/         # Formateadores y funciones puras sin estado.
└── types/       # Tipos compartidos del panel.
```

## Orden de extracción

1. Tipos y funciones puras, sin cambiar comportamiento.
2. Hook de datos y acciones de tenants.
3. Secciones visuales de tenants, branding y portal.
4. Billing/cartera, monitoreo y equipo de desarrollo.

`SaaSControlPanel.tsx` seguirá siendo el coordinador hasta que cada extracción tenga sus propias validaciones.
