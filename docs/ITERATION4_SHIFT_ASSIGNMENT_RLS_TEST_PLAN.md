# Plan local SQLite para el contrato de lectura de asignaciones worker

**Estado:** el modelo offline está implementado en `scripts/test_tenant_contract_model.py` y sus 11 casos pasan en SQLite en memoria. No acredita que la policy PostgreSQL esté aplicada ni que RLS funcione.

## Regla de costo y alcance

El usuario no pagará Supabase. No intentar proyectos o branches que generen cargos ni mejorar el plan de la organización. La organización alcanzó su cuota gratuita; un proyecto nuevo fue rechazado y el usuario rechazó el branch cotizado a US$0,01344/hora. No se creó ningún recurso ni hubo cargos. Si la cuota bloquea staging, parar y usar el modelo local. El único proyecto existente, `BJSIG`, es producción y no se usa para pruebas.

SQLite puede servir como base temporal para un modelo de contrato con tenants, RUTs y asignaciones sintéticas. Sin embargo, SQLite no ejecuta PostgreSQL RLS, `CREATE POLICY`, las funciones `current_tenant_id()`/`current_worker_rut()` ni Supabase Auth/JWT. Estos casos no cuentan como evidencia de RLS.

## Regla que se modela

La migración `supabase/migrations/20261201221403_iteration4_shift_assignment_worker_read.sql` define una policy `RESTRICTIVE` de `SELECT` sobre `public.shift_assignments`. Exige `tenant_id = current_tenant_id()` y, para el rol `worker`, igualdad entre `worker_rut` y `current_worker_rut()` después de normalizar mayúsculas, puntos, espacios y guiones. Las policies restrictivas se combinan con las permisivas existentes. La migración no cambia escrituras ni filtra por estado activo.

El modelo SQLite representa sólo estos resultados esperados. No ejecuta la migración ni sustituye sus policies.

## Base local y datos sintéticos

Usar Python `sqlite3` de la biblioteca estándar y una base `:memory:` o archivo temporal con borrado garantizado. No usar una URL, llave, cuenta ni servicio de Supabase. La tabla de prueba contiene únicamente `assignment_id`, `tenant_id`, `worker_rut` y `active`.

Crear dos tenants sintéticos, A y B; workers A1 y A2 en A y B1 en B; un administrador de A; un developer asignado a A y otro sin asignación al tenant consultado; y un superadmin para probar el cambio explícito de contexto. Añadir RUTs ficticios y un caso con formato diferente entre fila y sesión. No copiar filas, UUIDs, correos ni RUTs reales.

El modelo debe recibir el contexto autorizado como dato de actor de prueba, nunca confiar en que un filtro de cliente cambie el tenant activo. Para un worker, debe combinar tenant activo y RUT normalizado propio. Para los demás roles, debe respetar el tenant activo y el conjunto de tenants autorizados definido por el fixture.

## Casos del modelo SQLite

| Actor/contexto | Intento | Resultado esperado del modelo |
| --- | --- | --- |
| Worker A1 en tenant A | Leer asignaciones propias | Sólo filas A1 |
| Worker A1 en A | Consultar el RUT de A2, aunque comparta tenant | Cero filas A2 |
| Worker A1 en A | Consultar fila/tenant B o cambiar filtros a B | Cero filas de B |
| Worker A2 en A | Leer asignaciones | Sólo filas A2 |
| Worker B1 en B | Leer asignaciones | Sólo filas B1 |
| Worker con tenant o RUT vacío/nulo | Leer asignaciones | Cero filas |
| Worker con RUT en formato equivalente | Consultar una fila con puntos/espacios/guiones distintos | Permitido sólo para el mismo RUT normalizado |
| Admin A | Consultar tenant A y luego UUID de B | Filas de A; ninguna de B |
| Developer asignado a A | Consultar A y luego B no asignado | A permitido; B denegado |
| Developer sin asignación | Consultar el tenant objetivo | Cero filas |
| Superadmin | Cambiar contexto entre A y B | Sólo filas del tenant activo en cada consulta |
| Fila activa e inactiva del mismo worker | Consultar desde el modelo | El modelo de RLS no filtra por `active`; la UI requiere decisión aparte |

Los casos de manipulación de UUID, RUT y `tenant_id` verifican que el modelo mantenga el scope aunque el filtro solicitado cambie. Registrar IDs esperados y resultados, no sólo conteos genéricos.

## Ejecución sin costo

El test Python determinista ya crea una base SQLite en memoria, inserta únicamente fixtures sintéticos y verifica resultados por ID. El step `Offline tenant/RUT contract model` corre dentro del check requerido `checks`, sin secretos ni red. No habilita `tenant-e2e` ni `tenant-rls-catalog`.

Los dos jobs tenant actuales siguen apagados: dependen de secretos y consultan Supabase. No fijar sus variables en `true`, no cargar credenciales de `BJSIG` y no crear un Environment de Actions para simular staging.

Si en el futuro se requiere evidencia real de RLS, el único camino sin pago es un PostgreSQL/Supabase local ya disponible y aislado. Allí se necesitarían sesiones autenticadas sintéticas, no `service_role`. Si ese runtime no está disponible, reportar RLS como pendiente; no crear recursos remotos.

## Criterio de aceptación

Los 11 casos del modelo SQLite pasan, no acceden a la red y no dejan archivos ni datos. El informe lo identifica como simulación contractual. No marcar la policy, la migración ni RLS como probados hasta contar con una ejecución PostgreSQL real con sesiones autenticadas y synthetic fixtures.
