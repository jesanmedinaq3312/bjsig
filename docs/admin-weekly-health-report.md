# Reporte semanal de salud y uso SaaS

## Objetivo

Entregar cada lunes un resumen ejecutivo de las empresas administradas, priorizando problemas de operación, riesgo de disponibilidad y consumo de almacenamiento. El reporte debe distinguir datos faltantes de valores cero y no inventar métricas cuando un snapshot no exista.

## Cadencia y salida

- **Frecuencia:** semanal, lunes a las 09:00 en la zona horaria de la cuenta.
- **Destino:** resultado de la tarea programada.
- **Ventana:** situación actual más actividad de los últimos 7 días.
- **Orden:** resumen ejecutivo, empresas que requieren atención, almacenamiento, actividad y acciones sugeridas.

## Métricas clave

### Salud operativa

- Total de empresas vigentes; excluye empresas con estado `cortada`.
- Empresas saludables: `deployment_status` igual a `healthy` o `active`.
- Empresas que requieren atención: deployment `failed`, `degraded` o `stopped`, o ciclo de vida `suspendida`, `cortada` o `pendiente`.
- Eventos de las últimas 24 horas y de los últimos 7 días.
- Errores operativos de los últimos 7 días, agrupados por empresa.
- Último evento conocido por empresa, con fecha y tipo.

### Uso de almacenamiento

Por empresa vigente, usando el snapshot más reciente de `saas_tenant_usage_daily`:

- Bytes usados (`storage_bytes`).
- Cuota asignada (`plan_storage_limit_bytes`).
- Porcentaje de ocupación cuando exista cuota.
- Registros y archivos lógicos.
- Fecha del snapshot.
- Desglose por tipo cuando esté disponible.

Umbrales:

- **Crítico:** 90% o más.
- **Vigilar:** 75% a 89.9%.
- **Normal:** menos de 75% con cuota configurada.
- **Pendiente:** sin cuota o sin snapshot.

## Formato de entrega

```text
Reporte semanal SaaS — <fecha>

Resumen
- Empresas vigentes: <n>
- Salud normal: <n> (<porcentaje>)
- Requieren atención: <n>
- Eventos 7 días: <n>
- Errores 7 días: <n>

Prioridades
1. <empresa> — <estado> — <errores/evento más reciente>

Almacenamiento
- Críticas: <n>
- En vigilancia: <n>
- Sin snapshot/cuota: <n>
- Mayor ocupación: <empresa> — <usado>/<cuota> (<porcentaje>)

Actividad
- <empresa> — <último evento> — <fecha>

Acciones sugeridas
- <acción concreta para cada prioridad>
```

## Reglas de calidad

- Consultar solo columnas necesarias y paginar lecturas grandes.
- Calcular porcentajes a partir de los valores mostrados; si no hay denominador, mostrar `—`.
- Diferenciar `0` de dato faltante (`—`).
- No incluir credenciales, tokens, datos personales innecesarios ni payloads completos de eventos.
- Si falla una fuente, entregar el resto del reporte y marcar la sección como `No disponible` con la causa resumida.
