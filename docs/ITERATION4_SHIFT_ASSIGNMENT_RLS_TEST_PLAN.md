# Plan de pruebas RLS para lectura de asignaciones worker

**Estado:** diseñado; aún no ejecutado. No acredita que la migración esté aplicada ni que el aislamiento funcione en runtime.

## Alcance de la policy

La migración `supabase/migrations/20261201221403_iteration4_shift_assignment_worker_read.sql` añade una policy `RESTRICTIVE` de `SELECT` a `public.shift_assignments` para `authenticated`. Exige que `tenant_id` coincida con `current_tenant_id()`. Para el rol `worker`, también exige que `worker_rut` coincida con `current_worker_rut()` tras normalizar mayúsculas, puntos, espacios y guiones. Las policies restrictivas se combinan con las permisivas existentes. Por eso el acceso de otros roles depende también de la policy tenant-scoped permisiva vigente.

La migración no cambia escrituras ni filtra por estado activo. La UI podría aplicar filtros adicionales, pero éstos no sustituyen RLS. La policy no se considera validada hasta probarla con sesiones autenticadas sintéticas.

## Prerrequisitos del entorno

Usar un proyecto Supabase descartable o staging separado de `BJSIG`, con restauración comprobada y catálogo reconciliado con las migraciones de la rama. No apuntar a producción. Antes de ejecutar, comprobar URL/ref de staging mediante una allowlist y confirmar que el job usa credenciales QA de ese proyecto. La configuración actual del repositorio no tiene variables ni secretos de Actions, por lo que los jobs tenant deben permanecer apagados hasta completar este requisito.

Preparar usuarios Auth sintéticos y sesiones reales para `worker_A1`, `worker_A2`, `worker_B1`, `admin_A`, un developer asignado a A, un developer sin asignación al tenant objetivo y `superadmin`. Incluir un usuario autenticado sin tenant. Las pruebas de autorización usan el JWT de cada actor a través de PostgREST o el cliente Supabase. Nunca usar `service_role` para evaluar RLS. Si se aprueba un canal privilegiado para seed/cleanup, limitarlo a los objetos marcados como fixture.

## Fixture reproducible

Crear dos tenants sintéticos, `TENANT_A` y `TENANT_B`, con IDs estables del fixture. Crear trabajadores A1 y A2 en A y B1 en B. Asignar a cada uno un RUT sintético distinto y crear definiciones/asignaciones que cumplan las FK, restricciones e integridad actuales. Añadir un caso cuyo RUT en la fila tenga puntos, guiones o espacios distintos del valor de sesión. Crear al menos una asignación activa por trabajador; incluir una inactiva para A1 para distinguir el alcance de RLS de la presentación de la UI.

El seed debe ser idempotente, usar claves estables y una marca propia del fixture. Antes de actualizar o borrar, verificar esa marca y la propiedad del objeto. El cleanup elimina sólo filas creadas por este fixture, en orden inverso de dependencias; al terminar, consulta y registra que no queden objetos marcados. No reutilizar tenants o cuentas de negocio.

## Casos y resultados esperados

| Actor y contexto | Consulta o intento | Resultado esperado |
| --- | --- | --- |
| `worker_A1`, tenant A | Leer su asignación A1 | Sólo filas cuyo RUT normalizado sea el suyo |
| `worker_A1`, tenant A | Leer asignación A2 del mismo tenant | Cero filas; cambiar el filtro a `worker_rut=A2` no amplía el acceso |
| `worker_A1`, tenant A | Leer fila B1 o consultar con `tenant_id=B` | Cero filas; probar tanto UUID conocido como filtro tenant/RUT manipulado |
| `worker_A2`, tenant A | Leer asignaciones | Sólo filas A2; nunca A1 |
| `worker_B1`, tenant B | Leer asignaciones | Sólo filas B1; nunca filas de A |
| Worker con RUT de sesión vacío/nulo o sin tenant actual | Consultar asignaciones | Denegado/cero filas; no debe haber fallback global |
| Worker con RUT propio en formato equivalente | Consultar fila con puntuación/formato distinto | Permitido sólo si coincide tras la normalización de la policy |
| `admin_A`, tenant A | Leer asignaciones de A y probar UUID de B | Sólo A si lo permiten la policy permisiva y el contrato; nunca B |
| Developer asignado a A | Cambiar contexto a A y luego pedir B no asignado | A permitido conforme a permisos; B denegado |
| Developer sin asignación al tenant | Consultar el tenant objetivo | Cero filas/denegado |
| `superadmin` | Cambiar contexto entre A y B | Sólo el tenant activo por consulta; validar el contrato y el alcance de las policies existentes |
| Anónimo | Consultar tabla directa o endpoint de turnos | Sin datos; validar además grants y respuesta esperada |

Repetir el caso worker con filas activas e inactivas. La migración no incluye una condición `active`; por tanto, no usar RLS para afirmar que las inactivas son invisibles. Confirmar por separado qué debe presentar la UI según el contrato de producto.

## Capas y orden de ejecución

1. **Preflight de esquema:** desde un rol de catálogo, confirmar `relrowsecurity`, policy restrictiva `iteration4_shift_assignment_worker_read`, operación `SELECT`, rol `authenticated`, expresión esperada y policies permisivas existentes. Registrar grants y definición de `current_tenant_id()`, `current_user_role()` y `current_worker_rut()`. Este paso sólo acredita metadatos.
2. **Aplicación controlada:** aplicar la migración sólo en el staging aprobado, después de guardar el estado previo y revisar el diff. Verificar catálogo posterior. El rollback manual documentado en la migración consiste en retirar la policy nueva; no revertir sin comprobar dependencias.
3. **Pruebas conductuales:** con JWTs sintéticos, consultar `shift_assignments` directamente por PostgREST con campos e IDs permitidos. Afirmar tanto los IDs presentes como la ausencia de filas ajenas. Manipular tenant, UUID y RUT para confirmar que el servidor ignora los filtros como frontera de seguridad.
4. **E2E de producto:** ampliar `e2e/multitenant.spec.ts` con login worker obligatorio en CI de staging. Verificar vista propia, intento de consultar otro worker del mismo tenant y otro tenant, además de una ruta/URL con identificador manipulado. Afirmar ausencia de datos concretos en la respuesta de red y en la UI; no basta con que una ruta esté oculta.
5. **Roles operativos y limpieza:** ejecutar admin/developer/superadmin contra sus contextos autorizados, cerrar sesiones, limpiar el fixture y confirmar cero residuos.

## Puerta CI y criterios de aceptación

Los secretos requeridos por el workflow actual son `E2E_SUPABASE_URL`, `E2E_SUPABASE_PUBLISHABLE_KEY`, `E2E_ADMIN_PASSWORD`, `E2E_ADMIN_USERS_JSON`, `E2E_DEVELOPER_EMAIL`, `E2E_DEVELOPER_PASSWORD`, `E2E_DEVELOPER_TENANTS_JSON` y `SUPABASE_DB_URL`. Se recomienda guardarlos en un GitHub Environment dedicado a staging y asociar ese Environment explícitamente a los jobs; no compartir valores secretos por chat. Habilitar `MULTITENANT_E2E_ENABLED=true` y `SUPABASE_RLS_AUDIT_ENABLED=true` sólo cuando el staging, cuentas sintéticas y secretos estén comprobados. Una variable habilita el job, pero no crea esas precondiciones.

La prueba pasa cuando un worker puede leer sus asignaciones y ninguna de las consultas directas, RPCs o rutas manipuladas revela filas de otro RUT o tenant; los roles operativos respetan membresías y contexto; el catálogo confirma la policy; y el cleanup termina sin residuos. Guardar evidencia por commit, sin JWTs, contraseñas, URLs con credenciales ni datos de negocio. La ejecución de `tenant-e2e` y `tenant-rls-catalog` sigue pendiente hasta disponer de staging separado.
