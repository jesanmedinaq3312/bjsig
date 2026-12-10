# Plan de Iteración 5 — validación local sin costo

**Estado:** planificada; no activa todavía. Depende del cierre verificable de Iteración 4.

## Regla de costos

El usuario no pagará Supabase. No intentar proyectos o branches que generen cargos ni actualizar el plan. La organización BJSIG alcanzó su límite gratuito; Supabase rechazó un proyecto adicional y el usuario rechazó el branch de US$0,01344 por hora. No se creó ningún recurso ni hubo cargos. Si la cuota gratuita bloquea staging, parar y usar pruebas locales. `BJSIG` se considera producción y no se usa para pruebas.

## Propósito

Preparar pruebas repetibles de aislamiento por tenant sin servicio remoto ni credenciales. SQLite local puede probar un modelo contractual con tenants, RUTs y asignaciones sintéticas. No ejecuta PostgreSQL RLS ni Supabase Auth, así que sus resultados no cierran la validación RLS.

## Objetivos

1. Implementar el modelo contractual SQLite descrito en [`ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md`](ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md), usando `sqlite3` estándar, datos sintéticos y base en memoria/temporal.
2. Cubrir worker propio, otro worker del mismo tenant, otro tenant, tenant/RUT/UUID manipulados, RUT normalizado, roles admin/developer y contexto superadmin.
3. Ejecutar el modelo en CI offline, sin secretos y sin conexión de red.
4. Mantener los jobs remotos `tenant-e2e` y `tenant-rls-catalog` sin habilitar; sus variables no deben activarse ni apuntar a `BJSIG`.
5. Si ya existe un PostgreSQL/Supabase local gratuito y aislado, diseñar una fase separada para ejecutar la migración y RLS con sesiones sintéticas. No instalar ni crear infraestructura billable.
6. Registrar limitaciones, resultados y cleanup; dejar la validación real de RLS pendiente mientras no haya runtime PostgreSQL local.

## Puertas de entrada

- El modelo usa sólo datos ficticios y no conecta con Supabase.
- El script crea y elimina su base temporal de forma determinista.
- Las pruebas de modelo se denominan explícitamente SQLite/contractuales; no se presentan como evidencia RLS.
- Cualquier fase PostgreSQL local es no pagada, aislada y no usa `BJSIG`.

## Puertas de salida

- Los casos positivos y negativos del modelo SQLite pasan en local y CI.
- No hay red, secretos, datos reales ni archivos temporales remanentes.
- El reporte distingue con claridad modelo de contrato y RLS de PostgreSQL.
- Sólo una ejecución local PostgreSQL con sesiones autenticadas puede marcar RLS como validado; `service_role` no se usa como actor de prueba.
- Ningún proyecto, branch, upgrade o cargo de Supabase se creó para cerrar esta iteración.
