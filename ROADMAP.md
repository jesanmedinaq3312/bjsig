# Roadmap y cierre de brechas — BJSIGAPP

## Ajustes de pantalla y compresión — noviembre 2026

- [x] Fotos WebP con variantes pequeñas y grandes.
- [x] Aviso compacto sin superposición sobre el contenido móvil.
- [x] Vista demostrativa sin recortes en 320 px y barra superior en una línea a 1024 px.
- [x] Repetir verificaciones finales: ocho tamaños, fotos, controles, 79 pruebas y lint.
- [x] Publicar el avance en el PR #7; fusionado en `main`. Siguen pendientes los checks autenticados/RLS de Iteración 4.

**Actualizado:** 11 de diciembre de 2026. **Ámbito:** código local, migraciones versionadas y verificaciones remotas históricas. La rama Supabase `main` es la única disponible y no es un entorno de pruebas: no ejecutar allí E2E, RLS, fixtures ni validaciones runtime. Tras validación local y autorización explícita, la migración de hardening se aplicó y quedó registrada como `20261211044759 / auth_audit_admin_hardening`; no se ejecutaron pruebas remotas. No constituye una auditoría legal ni una validación completa con identidades sintéticas.

**Modularización concreta:** 100 % (3/3 entregables identificados completados): `AccessUserList`, helper compartido `formatBytes` y lookup puro `workerName`. Este indicador mide exclusivamente esos tres refactors, no el avance global del repositorio. Los tres se retiran del backlog activo.

## Política de Supabase y costo — vigente al 11 de diciembre de 2026

BJSIG tiene una sola rama Supabase, `main`; no existe una segunda rama ni staging. Las instrucciones anteriores que permitían pruebas sintéticas en `main` están sustituidas: no usar esa instancia para tests, fixtures, E2E, RLS o validación runtime. Sólo se puede aplicar una migración de producción con autorización específica y posterior a validación local. No crear otro proyecto/branch, subir el plan ni habilitar servicios con costo sin autorización explícita. La instrucción de Supabase no altera la autorización Git que se da expresamente para esta tarea.

SQLite sigue siendo un modelo contractual; no ejecuta PostgreSQL RLS, `CREATE POLICY`, Supabase Auth ni claims JWT. Las pruebas SQLite no validan RLS. La validación PostgreSQL/Auth requiere un entorno aislado autorizado. Las referencias en secciones históricas a permisos anteriores de usar `main` no son instrucciones vigentes.

## Optimización de ExcelJS — 10 de diciembre de 2026

**Avance acotado:** aislamiento de la carga inicial, **100 % verificado**; evaluación del umbral de warning, **100 % analizada / 0 % aplicada**; reducción del tamaño del chunk ExcelJS, **0 % implementado**. Estos porcentajes aplican sólo a esta iniciativa y no representan el avance general de BJSIG, cuyo porcentaje global se retiró por falta de metodología.

- [x] Confirmar que los dos exportadores usan `import("exceljs")` dentro de las acciones de exportación.
- [x] Confirmar con build limpio que `exceljs.min-*.js` es un chunk dinámico separado de `index-*.js` y `BjsigApp-*.js`: 929,56 kB minificado y 256,44 kB gzip.
- [x] Probar `build.rolldownOptions.output.codeSplitting.groups` en Vite 8/Rolldown 1.2.1. La regla renombró el chunk a `exceljs-*.js`, pero no redujo sus bytes. Un build de control desde `main` limpio también genera `rolldown-runtime-*.js` (1,10 kB; 0,62 kB gzip), por lo que no se atribuye ese asset a la regla experimental. No se conservó una configuración manual sin beneficio medible.
- [x] Evaluar `vite.build.chunkSizeWarningLimit: 1000`: eliminaría el warning actual porque el límite se mide en kB minificados y ExcelJS es 929,56 kB. El valor se aplica a todos los chunks, no sólo a ExcelJS, y no cambia los bytes entregados.
- [ ] Decidir si se acepta el límite global de 1000 kB. Si se aplica, comprobar el reporte completo de chunks para asegurar que no oculte warnings relevantes de otras dependencias.
- [ ] Evaluar un escritor XLSX ligero sólo para `BackupService.toExcel`, que no necesita estilos ni imágenes; conservar ExcelJS para el reporte con marca hasta validar una alternativa compatible.
- [ ] Comparar bytes de build y transferencia comprimida, y probar libros multihoja en Excel y LibreOffice antes de cambiar dependencias o formatos.

**Criterio de cierre:** ExcelJS no forma parte del bundle cliente inicial; cualquier alternativa reduce de forma medible la transferencia del flujo de exportación y conserva los datos requeridos. Si se eleva `chunkSizeWarningLimit`, documentarlo como política global de avisos, no como optimización del bundle. Diagnóstico: [`docs/VITE_VITEST_WARNING_TRIAGE.md`](docs/VITE_VITEST_WARNING_TRIAGE.md).

## Iteración activa — 4. Autorización Dev Team, evidencia remota y pruebas multi-tenant

**Estado:** iniciada. No se autoriza validar con datos sintéticos en la única rama Supabase `main`; las pruebas runtime permanecen bloqueadas hasta disponer de un entorno aislado autorizado. Esto no significa que las migraciones estén aplicadas ni habilita costos/branches adicionales. Los casos SQLite siguen siendo una simulación; no cuentan como prueba PostgreSQL RLS.

### Iteración 4 — objetivos y puertas de salida

**Objetivo:** convertir la regla de acceso del portal trabajador en un contrato verificable y preparar pruebas positivas/negativas de aislamiento tenant. El inventario remoto histórico ya está documentado; las pruebas runtime requieren un entorno aislado, no la rama Supabase `main`.

- [x] **Contrato de producto:** resolver “Dev Team-only” como administración, configuración, soporte y previsualización cruzada exclusiva del Dev Team; el worker conserva sólo su portal/RUT propio dentro del tenant activo. Documentado en [`docs/authorization-contract.md`](docs/authorization-contract.md).
- [x] **Inventario remoto:** obtener sólo catálogo de funciones, versiones, grants, tablas, columnas `tenant_id` y políticas RLS; comparar `worker-auth`, `worker-gdpr`, `harassment-report-submit` y `honeytoken-check` con las fuentes locales y registrar diferencias en [`docs/ITERATION5_REMOTE_CATALOG_INVENTORY.md`](docs/ITERATION5_REMOTE_CATALOG_INVENTORY.md). La migración de Iteración 4 no aparece aplicada y las funciones remotas permanecen sin cambios.
- [x] **Matriz de autorización:** documentar actores, rutas, operaciones, límites tenant/RUT y casos T01–T16 para dos tenants sintéticos en [`docs/ITERATION4_AUTHORIZATION_MATRIX.md`](docs/ITERATION4_AUTHORIZATION_MATRIX.md).
- [x] **Implementación local:** preparar `worker_portal_access_allowed`, `authorize_worker_portal` y políticas RLS restrictivas para solicitudes, QR y reportes/rectificaciones de asistencia.
- [ ] **Pruebas locales:** preparar un modelo contractual SQLite con tenants, RUTs y asignaciones sintéticas según [`docs/ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md`](docs/ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md). No contar esos resultados como prueba PostgreSQL RLS.
- [ ] **Barrera CI:** mantener typecheck, lint, unitarios, build y pruebas offline reproducibles. Los jobs `tenant-e2e` y `tenant-rls-catalog` deben permanecer deshabilitados mientras requieran acceder a la única instancia `main`. El job público `public-e2e` ya quedó separado y ejecutó 42/42 pruebas localmente el 28 de noviembre de 2026 con endpoints ficticios.
- [ ] **Cambios y despliegue:** no hacer pruebas ni fixtures en Supabase `main`. Para cada cambio de comportamiento, documentar el diff, impacto, verificación local y rollback; aplicar migraciones a `main` sólo con autorización específica.

**Criterio de cierre:** contrato de producto aprobado, inventario local/remoto con diferencias explicadas, matriz de acceso revisada, pruebas aisladas reproducibles y plan de despliegue/rollback presentado. La iteración no se marcará cerrada por tener sólo cambios de frontend o por una lectura superficial del catálogo.

### Revisión de CI y avance actual — 9 de diciembre de 2026

**Estado del cambio:** el [PR #7](https://github.com/jesanmedinaq3312/bjsig/pull/7) está fusionado. La política de lectura de asignaciones está versionada en `main` como `supabase/migrations/20261201221403_iteration4_shift_assignment_worker_read.sql`. Esta revisión no la aplicó ni la probó contra Supabase.

**Estado actual de CI:** el run de `main` [47870448542](https://github.com/jesanmedinaq3312/bjsig/actions/runs/47870448542), sobre `683e612`, pasó `checks` y `public-e2e`; los dos jobs tenant se omitieron sin pasos. En el run más reciente del PR #26 [48360448487](https://github.com/jesanmedinaq3312/bjsig/actions/runs/48360448487), `public-e2e` pasó, ambos jobs tenant se omitieron y `checks` falló en `bun audit --production`. El hallazgo fue `unzipper@0.10.14`, transitivo por `exceljs`, con severidad alta ([GHSA-2756-j7rr-9464](https://github.com/advisories/GHSA-2756-j7rr-9464)); este fallo es independiente del cambio documental.

**Configuración de Actions y costo — revisión del 9 de diciembre:** GitHub no mostró variables, secretos de repositorio ni Environments. En esa fecha, los toggles `MULTITENANT_E2E_ENABLED` y `SUPABASE_RLS_AUDIT_ENABLED` estaban deshabilitados. La autorización posterior del propietario permite usarlos contra `main` con identidades sintéticas; siguen pendientes de configuración y no requieren crear un entorno Supabase pagado. La integración `gh` devolvió HTTP 403; My Browser permitió confirmar que esos recursos de Actions no estaban configurados en esa revisión.

**Hallazgos y correcciones propuestas:** `tenant-e2e` cubre navegación admin/developer, no lectura de asignaciones por worker. `tenant-rls-catalog` sólo comprueba que RLS esté habilitado en tablas públicas con `tenant_id`; no evalúa las policies ni su comportamiento. El wrapper `scripts/audit-tenant-rls.sh` estaba versionado como `100644`; el PR #26 propone cambiarlo a `100755`. `main` conserva el modo anterior hasta que se revise y fusione el PR.

**Plan de pruebas:** [`docs/ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md`](docs/ITERATION4_SHIFT_ASSIGNMENT_RLS_TEST_PLAN.md) propone una base SQLite en memoria para modelar worker propio, otro worker del mismo tenant, otro tenant y roles operativos. El modelo no ejecuta la policy ni prueba RLS. Sigue pendiente una prueba PostgreSQL local real.

**Límites de ejecución:** este sandbox no tiene Bun, Docker, Supabase CLI ni `psql`. Sólo se consultaron metadatos de proyectos/organización/costo; no se consultó esquema ni datos de Supabase. Crear un proyecto adicional fue bloqueado por la cuota gratuita; el usuario rechazó el branch pagado. No se creó ningún recurso ni hubo cargo.

**Próximos pasos:**
1. Implementar y ejecutar el modelo contractual SQLite sin red ni secretos.
2. Mantener `tenant-e2e` y `tenant-rls-catalog` deshabilitados mientras sólo haya una instancia Supabase de producción; no crear recursos billables ni tocar billing.
3. Ejecutar RLS en un PostgreSQL local o entorno aislado autorizado; si falta ese entorno, registrar la validación como pendiente y no usar `main`.
4. Resolver el hallazgo de `unzipper` por separado antes de exigir que el check `checks` quede verde.

### Instrucción directa para el próximo agente


Parte del `main` Git vigente. Sigue [`AGENTS.md`](AGENTS.md): Supabase sólo tiene la rama `main` y no debe usarse para pruebas. No crear otra rama/proyecto ni recursos billables. Mantén jobs remotos deshabilitados; SQLite es una simulación contractual, no prueba RLS. No uses `service_role` como actor RLS. El flujo Git debe seguir las instrucciones explícitas vigentes de la usuaria y las protecciones del repositorio.

## Iteración 5 — planificada: validación tenant aislada

**Estado:** planificada, no activa. Depende del cierre verificable de Iteración 4. El alcance incluye SQLite contractual offline; la validación PostgreSQL RLS sólo podrá incorporarse en un runtime local o entorno aislado autorizado, nunca en Supabase `main`. No contempla recursos Supabase pagados. El detalle está en [`docs/ITERATION5_PLAN.md`](docs/ITERATION5_PLAN.md).

- [ ] Implementar fixtures sintéticos en SQLite en memoria y ejecutar los casos de tenant/RUT.
- [ ] Añadir un job CI offline sin secretos para ese modelo, cuando exista el test.
- [ ] Mantener los jobs remotos apagados hasta configurarlos con credenciales QA sintéticas.
- [ ] Ejecutar pruebas RLS PostgreSQL en runtime local gratuito o en un entorno aislado autorizado; no crear infraestructura remota ni probar en `main`.

**Puerta de salida:** los casos del modelo SQLite pasan y se reportan como simulación. Eso no cierra RLS. Completar además una prueba PostgreSQL con sesiones autenticadas en local o en entorno aislado autorizado; si no se ejecuta, declarar RLS pendiente. Ningún resultado de prueba confirma por sí solo un despliegue.

### Iteración 1 — cuentas de plataforma

**Estado:** corrección local implementada; la ejecución de Deno/CI y los efectos Auth/allowlist/memberships con identidades sintéticas siguen pendientes.

- [x] Verificar el estado de `main`, historial reciente y consumidores de `canManageAccount`/`canGrantTenantRole`.
- [x] Impedir que un `developer` administre cuentas de plataforma o conceda roles `developer`/`superadmin`.
- [x] Rechazar scopes tenant vacíos y conservar la administración de tenants asignados.
- [x] Añadir pruebas unitarias para developer, superadmin, elevación de privilegios y scope vacío.
- [x] Eliminar la revalidación duplicada basada en `tenantIds.every(...)` durante el borrado; la decisión centralizada es la única puerta.
- [ ] Ejecutar las pruebas nuevas de Deno; Deno no está disponible en este checkout. Dependencias Bun se instalaron desde el lockfile y permitieron ejecutar la validación TypeScript/React documentada arriba.
- [ ] Validar los efectos Auth/`allowed_emails`/`tenant_memberships` sólo en un entorno aislado autorizado; no ejecutar esas pruebas en la única instancia `main`.

### Iteración 2 — evidencia y criterios

- [x] Confirmar que `attendance_integrity_remediation` y `server_attendance_authorization` ya estaban aplicadas; no se reaplicó historial remoto.
- [x] Aplicar `20261117171959 / attendance_summary_authorization` en el único proyecto `BJSIG`.
- [x] Mover el cálculo a `private.attendance_summary_unchecked`, sin ejecución para `anon`/`authenticated`.
- [x] Proteger el wrapper público con sesión, tenant activo/asignado, rol efectivo, permisos efectivos y RUT propio para `worker`.
- [x] Verificar remotamente `SECURITY DEFINER`, privilegios y `EXECUTE` sólo para `authenticated`.
- [x] Verificar `git diff --check` y la estructura de la migración local.
- [ ] Ejecutar pruebas runtime negativas/positivas con worker, roles tenant, developer asignado, superadmin y dos tenants sintéticos en un entorno aislado autorizado; no usar Supabase `main`.

**Evidencia de Iteración 2:** migración registrada remotamente como `20261117171959`; `attendance_summary` tiene `authenticated_execute=true` y `anon_execute=false`; helper privado y autorización no tienen ejecución para roles cliente. La validación de datos/RLS con identidades reales no se declara cerrada por ausencia de staging separado.

### Iteración 3 — hero público configurable

**Estado:** completada en código y aplicada/verificada por catálogo en `BJSIG`; la definición versionada local es `20261117183000_public_landing_hero_link.sql` y Supabase la registró mediante la aplicación directa como `20261117172816 / public_landing_hero_link`. La suite E2E pública completa pasa en los tres viewports.

- [x] Agregar `hero_link_url` al contrato seguro de `visual_assets`, aceptando sólo HTTPS, rutas internas o anclas locales.
- [x] Mostrar el fondo del hero como enlace accesible detrás del H1, sin bloquear botones, navegación ni lectura del contenido.
- [x] Exponer el enlace en el editor de Landing principal del panel Dev Team y conservar la previsualización responsive.
- [x] Añadir regresión de sanitización y smoke E2E para 390, 768 y 1440 px, incluyendo ausencia de overflow horizontal.
- [x] Aplicar `public_landing_hero_link` en `BJSIG`; la RPC de escritura conserva `SECURITY DEFINER`, `anon_execute=false` y `authenticated_execute=true`.
- [x] Ejecutar typecheck, ESLint, Vitest (68), build, auditoría Bun y pruebas Deno (18) después de instalar las dependencias y runtimes.
- [x] Ejecutar E2E aislado del hero en 390, 768 y 1440 px: 3/3 pasan.
- [x] Corregir robots.txt estático y actualizar el flujo E2E de consentimiento/captura GPS; suite pública completa: 42/42 pasan.

**Evidencia de Iteración 3:** `update_public_landing_settings(jsonb)` remoto valida `hero_link_url`; la RPC de lectura mantiene `anon_execute=true` y `authenticated_execute=true`; no se modificaron filas operativas. La suite runtime pública completa pasa en desktop, móvil y tablet (42/42).

> Se retiró el porcentaje global heredado de 78 %: no había una metodología vigente para calcularlo. Los estados anteriores por fase son registros históricos y no prueban por sí solos que una migración siga aplicada en Supabase.

## Estado comprobable de esta revisión

- **Código local:** el producto contiene módulos de SaaS, personas, portal de trabajador, turnos, asistencia QR, nómina, Ley Karin, incidentes/CPHS, Gobierno de Datos y registros de auditoría.
- **Validación local de esta revisión:** Vitest pasó con 33 archivos/112 pruebas, `tsc --noEmit`, build Vite y ESLint pasaron; ESLint terminó sin errores ni warnings. Las pruebas Deno no se ejecutaron porque Deno no está instalado.
- **Supabase/hosting:** `worker-auth` remoto observado en v49 no exige tokens Turnstile; `/auth/v1/settings` no mostró un indicador público de CAPTCHA. En esta revisión se aplicó la migración `20261211044759 / auth_audit_admin_hardening`, confirmada en el historial remoto. No se ejecutaron pruebas ni se verificó el comportamiento runtime en producción. El ajuste CAPTCHA del dashboard sigue sin confirmar; otras migraciones locales no se presumen aplicadas.
- **Asistencia/GPS:** el código usa fecha laboral `America/Santiago`, instante UTC, captura GPS reciente al procesar QR y ya no ofrece sobrescritura en la interfaz. La migración append-only `20261109070000_qr_attendance_marks_immutable.sql` está versionada, pero no se ha aplicado; requiere autorización específica. No hay staging y `main` no se usa para pruebas.
- **Portal de trabajador:** existe en el código y forma parte del flujo de producto. Por instrucción del cliente se retiró Turnstile/CAPTCHA de los fuentes locales; signup público continúa cerrado. La versión remota v49 no contiene la barrera Turnstile, pero difiere de la fuente local y no se desplegó. El CAPTCHA de Supabase Auth y el smoke test de ingreso con worker sintético siguen pendientes. No asumir que el portal sea “Dev Team-only”.

## Seguimiento de los requisitos adjuntos

| Área                           | Estado observado en el repositorio                                                                                                                                                                | Pendiente para cierre                                                                                                                                                                                                                                                                                 |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **A. Asistencia electrónica**  | Hay marcación QR, coordenadas/precisión, fecha Chile e inmutabilidad preparada para `qr_scan_events`. La interfaz ya no permite sobrescribir directamente.                                        | Si se autoriza, aplicar migración de inmutabilidad; no hacer pruebas en `main`. Construir regularización con consentimiento bilateral; comprobante inmediato por email; perfil de fiscalización de sólo lectura; reporte de jornada/horas extra firmado. No declarar validación legal de las marcas. |
| **B. Nómina y remuneraciones** | Hay periodos, cálculo de liquidaciones y exportación Excel por periodo. `src/lib/siiExport.ts` exporta CSV de facturas/DTE, no el LRE oficial de remuneraciones.                                  | Crear/exportar el formato LRE oficial vigente y probarlo con Mi DT; tipificar haberes/descuentos; añadir evidencia verificable de entrega/recepción de liquidación.                                                                                                                                   |
| **C. Ley Karin**               | Existe canal y módulo de seguimiento, estados, fecha límite mostrada como 30 días, notas y notificación de resultado.                                                                             | Validar reglas y cómputo con asesoría; implementar plazo de 3 días hábiles y notificaciones/derivación; registrar medidas de resguardo; completar informe y envío formal; integrar anexo/protocolo aprobado. La UI actual no prueba cumplimiento del proceso.                                         |
| **D. Datos y ciberseguridad**  | Existe Gobierno de Datos e inventario de activos. La migración `20261109060000_privacy_processing_inventory.sql` y la línea base están en el repositorio.                                         | Aplicar migración sólo con autorización; pruebas de esquema/comportamiento sólo en entorno aislado, no en `main`. Completar datos legales reales del responsable/DPO; DPA por cliente; flujo ARCO+ con recepción, responsable, SLA y evidencia; confirmar proveedores, transferencias, retención y borrado. |
| **E. Prevención y mutualidad** | Hay módulo de incidentes, exportación PDF prellenada DIAT/DIEP y registros de reuniones CPHS. El PDF de incidente es un prellenado, no se ha validado como formulario oficial de cada mutualidad. | Validar campos y formato con ACHS/Mutual/IST; completar trazabilidad DIAT/DIEP; verificar constitución, actas, reuniones y acuerdos CPHS, incluyendo reglas de aplicabilidad, con especialista.                                                                                                       |

## Prioridades de implementación

### P0 — Mantener estado veraz y evitar cambios de producción no verificados

1. Confirmar en Supabase Auth → Security/CAPTCHA que el challenge esté desactivado; comparar `worker-auth` v49 con el código local y desplegar sólo tras revisión. Completar el smoke test con identidad worker sintética, verificando rate limits, autenticación y alcance RLS.
2. Comparar el esquema/migraciones remotos con el checkout antes de aplicar cambios. Empezar con lectura/dump de esquema sin datos y registrar qué versión de cada migración está desplegada.
3. Desplegar/probar por separado `geolocation=(self)` en el hosting y la migración de inalterabilidad QR. Confirmar permisos de navegador, captura bajo acción, posiciones vencidas, cola offline, duplicados y comportamiento ante rechazo de GPS.
4. Validar si la política real del producto permite autoservicio de trabajador. La matriz de autorización debe preservar RLS y a la vez ser coherente con el portal de trabajador que ofrece BJSIGAPP.

### P1 — Completar la asistencia del adjunto

**Estado de regularización en código local:** existe una tabla con propuesta administrativa y respuesta del trabajador; la interfaz del portal ahora expone esa respuesta. Se agregó una migración posterior de hardening que impide RUT vacío, exige coherencia entre `scan_event_id`, tenant y RUT, fortalece la inmutabilidad y hace null-safe la autorización del RPC. Esa migración no está aplicada. El proyecto Supabase disponible es `main`; no hay staging. No ejecutar pruebas en `main`; para validar permisos y flujos hace falta un entorno aislado autorizado. La dirección funcional solicitada aquí sigue siendo distinta (trabajador inicia, supervisor revisa y consiente). No marcar este entregable como completo hasta resolver esas diferencias y validar de forma segura.

1. Diseñar la tabla/flujo de solicitudes de regularización append-only: solicitud del trabajador, evidencia/motivo, revisión y consentimiento del supervisor; conservar marca original y registrar resultado.
2. Enviar comprobante por cada entrada, salida y colación con fecha/hora Chile, tipo, ubicación/precisión reportada e IP si corresponde; definir proveedor, errores, reintentos, privacidad y trazabilidad.
3. Preparar vista de fiscalización sólo lectura y reporte semanal/mensual con confirmación del trabajador y desglose ordinario/extraordinario.
4. Validar reglas laborales con asesoría antes de usar la función como control oficial de jornada.

### P2 — Completar Ley Karin y remuneraciones

- Ley Karin: plazo de 3 días hábiles, medidas de resguardo, notificaciones, cálculo de plazos, informe final y registro de remisión/investigación; probar permisos, confidencialidad y auditoría.
- Nómina: modelar el archivo LRE por versión del formato oficial, agregar validaciones y tests con ejemplos sintéticos, documentar export/import y conciliación.
- Liquidaciones: acuse de entrega por persona, con fecha/hora, artefacto/versionado, estado de lectura/firma y trazabilidad de reintentos.

### P3 — Privacidad, incidentes y CPHS

- Completar inventario por tratamiento, rol responsable/encargado, finalidad, base, titulares, destinatarios/países, conservación y eliminación.
- Preparar DPA, canal y SLA ARCO+, protocolo de incidentes, medidas y evidencias de privacidad; revisión legal antes de publicarlos.
- Diferenciar claramente un PDF prellenado de DIAT/DIEP de un formulario oficial aceptado por una mutualidad.
- Verificar CPHS: constitución, actas mensuales, acuerdos, responsables, vencimientos y condiciones de aplicabilidad en normativa vigente.

### P4 — Pruebas y operación

- E2E con cuentas sintéticas: worker sólo propio registro, roles tenant, Dev Team con memberships, dos tenants, MFA, permisos negativos y cambio/logout de tenant.
- Staging aislado, seed sintético, restauración comprobada, rollback por migración y monitoreo de Edge/RLS.
- Pruebas de accesibilidad, teclado, lectores de pantalla y contraste.
- Confirmar hosting/CSP/Permissions-Policy, URL de Auth, secretos, correo y retención real antes de publicar.

## Hitos anteriores conservados como historia

Las fases previas registraron implementación en el código de: contrato de permisos y planes; Equipo Dev/memberships; turnos y su historial; branding; notificaciones y acuses; cartera y contratos SaaS; onboarding; Gobierno de Datos; reglas de IP y aislamiento de logs. Las entradas históricas sobre migraciones “aplicadas”, pruebas E2E, porcentajes o despliegues reflejan la evidencia de sus fechas; deben volver a comprobarse antes de tratarlas como estado remoto actual.

La Fase de autorización/seguridad sigue **en progreso**. Parte del hardening local ya existe (migraciones de alcance sensible, guardas de autenticación, minimización y documentos de privacidad), pero faltan reconciliación de esquema, pruebas reales multi-tenant en un entorno aislado, restauración, despliegue y resolución de bloqueos de producto. Supabase `main` no debe usarse como sustituto de staging para pruebas. El inventario de referencia [`docs/PHASE0_INVENTORY_20261101.md`](docs/PHASE0_INVENTORY_20261101.md) es una fotografía del 1 de noviembre y debe leerse como histórica cuando discrepe del código actual.

## Puertas para marcar un requisito como cerrado

Un requisito sólo se marcará **completado** cuando tenga: implementación en código, pruebas automáticas/negativas aplicables, migración y permisos probados en runtime aislado autorizado cuando corresponda, confirmación de despliegue, evidencia operativa y aprobación legal/cliente si afecta derechos laborales o datos personales. Si no existe entorno aislado, mantenerlo pendiente; nunca usar `main` productiva para pruebas. Una vista, plantilla o archivo exportable por sí solo no cumple esta puerta.

### Documentos de apoyo

- [`SECURITY_DEPLOYMENT_CHECKLIST.md`](SECURITY_DEPLOYMENT_CHECKLIST.md): operaciones pendientes de hosting/Supabase y cambios locales no aplicados.
- [`docs/PRIVACY_COMPLIANCE_BASELINE.md`](docs/PRIVACY_COMPLIANCE_BASELINE.md): línea base de privacidad y límites.
- [`docs/PHASE0_INVENTORY_20261101.md`](docs/PHASE0_INVENTORY_20261101.md): revisión histórica de sólo lectura.
- [`PRODUCT.md`](PRODUCT.md): propósito del producto y límites de comunicación pública.
