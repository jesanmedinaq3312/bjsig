# Plan: refactorización por etapas y endurecimiento de seguridad

Objetivo: dividir las pantallas más grandes sin cambiar lo que ve el usuario, pasar las vistas privadas a direcciones reales y cerrar los puntos débiles en el orden de riesgo.

## Fase 1 — Seguridad primero (mayor riesgo)
1. Ejecutar el escaneo de seguridad rápido y el profundo, y ordenar los hallazgos por gravedad.
2. Aislamiento entre empresas: revisar que todas las tablas con `tenant_id` tengan reglas que impidan leer o escribir datos de otra empresa. Agregar una prueba por tabla crítica (Tesorería, Trabajadores, Ley Karin, documentos).
3. Validación en el servidor de acciones sensibles: marcación de asistencia (GPS y hora validados en el servidor, no solo en el navegador), montos y fechas de Tesorería, y cambios de rol.
4. Archivos: facturas y documentos solo con enlaces firmados de corta duración y validar el tipo y el tamaño también en el servidor.
5. Revisar las funciones del servidor con privilegios (`saasDataCatalog.functions.ts`) para confirmar que verifican la sesión, el rol de dueño de la plataforma y la verificación en dos pasos antes de usar el acceso de administrador.
6. Encabezados de seguridad (CSP, no-frame, no-sniff) y límites de intentos en el ingreso de trabajadores. CAPTCHA no se reintroduce (es regla del proyecto).

## Fase 2 — Modularizar las pantallas grandes
Mismo patrón que Tesorería: carpeta por pantalla con `types.ts`, un hook de datos y componentes por pestaña. La exportación pública de cada pantalla no cambia.
| Pantalla | Líneas | División |
| --- | --- | --- |
| Treasury.tsx | 878 | terminar: hook `useTreasuryData`, pestañas Movimientos, Arqueo, Proveedores y Servicios |
| EppWarehouse.tsx | 1003 | inventario, entregas, trazabilidad y formularios |
| Dashboard.tsx | 866 | tarjetas de indicadores y paneles independientes |
| Trainings.tsx, SecurityBreaches.tsx, Vacations.tsx | 750–830 | tipos, hook y pestañas |
| PublicLanding.tsx | 1099 | una sección por archivo (solo si lo pides, por regla de la landing) |

Las fórmulas de negocio (arqueo, saldos, días de vacaciones) pasan a `src/lib` con pruebas.

## Fase 3 — Direcciones reales para las vistas privadas
Hoy `App.tsx` decide qué pantalla mostrar usando una preferencia guardada en el navegador (`VIEW_STORAGE_KEY`).
1. Crear un layout `_authenticated` con la sesión, la empresa activa y el control de GPS.
2. Mover cada pantalla a su propia ruta (`/app/tesoreria`, `/app/trabajadores`…), una por una.
3. Reemplazar el estado guardado por la URL: enlaces directos, botón atrás y carga por partes.
4. Redirigir las direcciones antiguas.

## Orden de entrega
```text
Fase 1 (seguridad) -> Fase 2 (Tesorería, EPP, Dashboard...) -> Fase 3 (rutas, pantalla por pantalla)
```
Cada paso queda verificado (tipos, pruebas y revisión en la vista previa) y guardado por separado.

## Detalles técnicos
- Las pruebas de aislamiento entre empresas necesitan acceso de lectura al backend externo; si no está disponible, se entregan como scripts SQL de solo lectura.
- Las reglas nuevas de arquitectura se registran en AGENTS.md.
