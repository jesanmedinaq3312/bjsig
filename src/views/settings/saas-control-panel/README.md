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

## Directorio de empresas

`components/TenantDirectoryPanel.tsx` reúne el directorio, la papelera y sus acciones visuales mediante propiedades y callbacks tipados. El coordinador conserva la creación, clonación, edición, cambios de ciclo de vida, entrada a empresas, confirmaciones, auditoría y modales compartidos.

`components/TenantDirectoryPanel.test.tsx` comprueba los callbacks, los destinos de ciclo de vida, la separación de empresas archivadas y los bloqueos durante operaciones en curso o al intentar entrar a una empresa inactiva.
