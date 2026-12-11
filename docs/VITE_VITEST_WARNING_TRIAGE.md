# Diagnóstico de warnings de Vite, Nitro y Vitest

## Alcance y baseline

La revisión parte de `9bd84d334323321ee9d00b36723c4557e6925439` (PR #30 ya fusionado). El baseline se obtuvo desde un checkout y salida de build limpios con `bun.lock` congelado. Entorno de revisión: Bun 1.4.5 ARM64, Node 22.23.4, Vite 8.3.8, Vitest 5.1.1, `@lovable.dev/vite-tanstack-config` 2.28.0 y Nitro 3.0.260603-beta.

En esa revisión se reprodujeron estos avisos:

- `vite-tsconfig-paths` indica que Vite ofrece `resolve.tsconfigPaths` nativo.
- Nitro/Rolldown anuncia que `inlineDynamicImports` se ignora cuando hay `codeSplitting`.
- La compilación de cliente marca el chunk `exceljs.min` de 929.56 kB (256.44 kB gzip) por superar 500 kB.
- Vitest advierte que `__dirname` no es compatible con `configLoader: 'native'` y reporta 33 instancias JSDOM (26.19 s acumulados).
- Se observó además una clave `noUncheckedSideEffectImports` duplicada en `tsconfig.json`.

Los 107 avisos `MODULE_LEVEL_DIRECTIVE` y el aviso `debugName` mencionados en una compilación anterior no reaparecieron en este baseline. Tampoco reapareció una advertencia de TanStack relativa a `inputValidator`; la migración a `.validator(...)` permanece sin esa advertencia. No se añadieron filtros globales ni supresiones de warnings.

## Cambios aplicados

- Nitro se actualizó de `3.0.260603-beta` a `3.0.261103-rc`. La versión fijada anterior pasaba `inlineDynamicImports: false` junto con los grupos de code splitting en la ruta de build Rolldown. El adaptador actualizado elimina esa propiedad redundante antes de invocar Rolldown; el build posterior confirma que desapareció el warning y que la salida continúa dividida en chunks.
- `vitest.config.ts` resuelve el alias mediante `fileURLToPath(new URL(..., import.meta.url))`, sin `__dirname` y compatible con ESM.
- Se eliminó la clave duplicada de `tsconfig.json`.

## Límites upstream que permanecen

### `vite-tsconfig-paths`

La configuración Vite está gestionada por `@lovable.dev/vite-tanstack-config`. El wrapper fijado en el proyecto importa e inserta `vite-tsconfig-paths`; su superficie tipada no expone una opción para excluir ese plugin. Se revisó también la versión publicada 2.30.1: continúa insertándolo y mantiene el peer dependency. Añadir además `resolve.tsconfigPaths: true` no retiraría el plugin ni el aviso y duplicaría mecanismos de resolución. Por ello no se modificó ni duplicó la configuración administrada. El warning queda pendiente de una versión upstream que migre a la opción nativa o exponga un override soportado.

### Directivas `"use client"` y `debugName`

No se reprodujeron los warnings correspondientes en el build limpio actual, por lo que no se agregó preservación ni filtro. BJSIG usa React/TanStack Start con SSR e hidratación, no React Server Components; las directivas son marcadores de frontera RSC y esta compilación no está configurada como pipeline RSC. Si vuelven a aparecer, se debe comprobar primero el build exacto y el grafo afectado, sin asumir que el warning de parser cambia el SSR. Nitro genera el grupo de dependencias con una función `name`; la API de configuración administrada no ofrece un override público para añadirle `debugName`. Como el warning no apareció en esta revisión, no se introdujo una configuración no soportada.

### ExcelJS

`src/lib/backup.ts` y `src/lib/exportExcel.ts` importan ExcelJS de forma dinámica. En el grafo generado, `exceljs.min` es un asset separado (`929.56 kB`, `256.44 kB` gzip); ni `index-*.js` ni `BjsigApp-*.js` contienen la librería. `exportExcel-*.js` es pequeño y remite al módulo dinámico. ExcelJS también queda como biblioteca del bundle servidor. La carga del cliente es bajo demanda; no se elevó el límite global ni se cambió de biblioteca. La advertencia de tamaño permanece asociada a ese chunk, y cualquier reducción debe justificar compatibilidad de libros, estilos y formatos exportados.

#### Prueba posterior de agrupación explícita

El 10 de diciembre de 2026 se comparó el build base con una regla de Rolldown `build.rolldownOptions.output.codeSplitting.groups` dirigida a `node_modules/exceljs/dist/exceljs.min.js`. El build base ya genera `exceljs.min-*.js` como dependencia dinámica independiente; los assets `BjsigApp-*.js` e `index-*.js` no contienen ExcelJS. La regla explícita sólo cambió el nombre a `exceljs-*.js` y no redujo el tamaño (`929.55 kB`, `256.44 kB` gzip). El asset compartido `rolldown-runtime-*.js` mide `1.10 kB` (`0.62 kB` gzip) y también aparece en el build de control desde un worktree limpio de `main`, así que no se atribuye a la regla. No se conservó configuración manual porque el split dinámico automático ya aísla ExcelJS y la agrupación no reduce bytes.

#### Umbral de advertencia de Vite

Vite permite configurar `build.chunkSizeWarningLimit`, en kB minificados. En la configuración del proyecto, la opción se escribiría como `vite: { build: { chunkSizeWarningLimit: 1000 } }`. Ese valor evitaría el warning actual de ExcelJS (`929.56 kB`), pero se aplica a todos los chunks y sólo cambia el umbral de diagnóstico; no reduce el código ni la transferencia. No se aplicó. La decisión pendiente es si se acepta un límite global de 1000 kB después de revisar también los demás chunks. Referencia: [opciones de build de Vite](https://vite.dev/config/build-options#build-chunksizewarninglimit).

## Verificación posterior

- `bun install --frozen-lockfile --ignore-scripts`: completado sin cambios adicionales y sin generar otro lockfile.
- `bun run build`: completado; desapareció el aviso `inlineDynamicImports`. Permanecen el aviso del wrapper `vite-tsconfig-paths` y el límite de tamaño por el chunk ExcelJS. No aparecieron `MODULE_LEVEL_DIRECTIVE`, `debugName` ni warning TanStack de validator.
- `bun run test`: 33 archivos y 112 pruebas aprobados; desapareció el warning de `__dirname`. El resumen de Vitest aún registra 33 creaciones JSDOM.
- `bun run typecheck` y `bun run lint`: aprobados.
- La prueba exploratoria con `pool: 'vmThreads'` completó 32/33 archivos y 109 pruebas, pero falló al importar `ByteLengthQueuingStrategy` en `src/lib/saasDataCatalog.test.ts`; no se cambió el pool porque la suite normal conserva compatibilidad e aislamiento.
- El modelo offline SQLite de tenant/RUT aprobó 11 pruebas. No valida PostgreSQL RLS, Auth ni JWT.
- La suite E2E pública local, ejecutada dos veces con los mismos placeholders de CI y sin conexión a Supabase de producción, dio 44/45 pruebas en ambas corridas. El único fallo fue el encabezado de `/privacidad` en Chromium desktop bajo carga paralela; la misma prueba pasa al ejecutarse de forma aislada (1/1). Se registra como fallo local bajo concurrencia; no se modifica ni se oculta la aserción. El job remoto `CI/public-e2e` sí pasó.
- Deno no está instalado en el entorno local, así que los tests Deno no se ejecutaron allí. El job remoto `CI/checks` pasó, incluidas las verificaciones configuradas en ese workflow.
- No se ejecutaron pruebas autenticadas/RLS contra Supabase. La rama de producción no se usó; `CI/tenant-e2e` y `CI/tenant-rls-catalog` se omitieron conforme a la falta de staging y a las variables de activación no configuradas.
- El PR [#31](https://github.com/jesanmedinaq3312/bjsig/pull/31) quedó fusionado mediante merge commit `bcf13e399581b23903a182cc56098358bfcf7de4` después de pasar `CI/checks` y `CI/public-e2e`.

## Revalidación local — 11 de diciembre de 2026

En la rama `fix/auth-audit-hardening` se repitieron las verificaciones con los binarios locales, sin ejecutar tests remotos ni usar Supabase para pruebas:

- `vite build`: aprobado. Continúa el aviso del plugin upstream `vite-tsconfig-paths` sobre `resolve.tsconfigPaths` nativo y el warning de chunks mayores a 500 kB asociado a ExcelJS y a chunks de servidor. La configuración Vite está envuelta/administrada por Lovable; no se añadió una supresión ni se cambió el umbral global. El warning de Nitro/Rolldown `inlineDynamicImports` no reapareció.
- Vitest: **33 archivos, 112 pruebas aprobadas**. El resumen sobre instancias JSDOM es informativo; no se observó warning de `__dirname`.
- `tsc --noEmit`: aprobado.
- ESLint: repetido después de corregir el formato detectado y retirar el único warning `any`; terminó sin errores ni warnings.
- Las pruebas Deno continúan sin ejecutar porque Deno no está instalado en este entorno.

Por tanto, el ruido upstream de `vite-tsconfig-paths` y el aviso de tamaño del bundle no están corregidos: se documentan como pendientes con causa conocida, en lugar de ocultarlos. No se corrieron pruebas de Supabase, E2E autenticadas ni RLS en producción.
