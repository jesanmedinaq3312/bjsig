# Ampliar la sección "Preguntas" de la landing

## Objetivo
Pasar de 5 a unas 14 preguntas que respondan dudas reales de compra y, a la vez, promocionen la app (ahorro de tiempo, control, seguridad, "no te quedes atrás"), cerrando con un llamado a pedir la demo. Se mantienen intactos el H1/H2 de la landing.

## Preguntas nuevas (se suman a las 5 actuales)
1. ¿Cuánto tiempo ahorra mi equipo? — Adiós a planillas y papeles: asistencia, documentos y firmas en un solo lugar; reportes listos en minutos.
2. ¿Cómo marcan asistencia los trabajadores? — Escaneo QR desde el celular, con ubicación y registro de cada marca.
3. ¿Cuánto demora implementarlo? — Configuración guiada por nuestro equipo: empresa, módulos, permisos e identidad; carga inicial de trabajadores.
4. ¿Mis datos están seguros? — Acceso por roles, verificación en dos pasos para administradores, separación de datos por empresa y registro de actividad.
5. ¿Me ayuda con la Ley Karin, prevención y la Dirección del Trabajo? — Canal de denuncias, matriz de riesgos, charlas, EPP y documentos ordenados para fiscalizaciones (sin reemplazar asesoría legal).
6. ¿Funciona en celular? — Sí, el portal del trabajador y el panel se usan desde cualquier dispositivo.
7. ¿Puedo usar los colores y el logo de mi empresa? — Identidad visual propia por empresa.
8. ¿Qué pasa si crece mi empresa o abro otra sucursal? — Agregas empresas, sucursales y módulos sin cambiar de sistema.
9. ¿Cómo se contrata y cuánto cuesta? — Plan según módulos y cantidad de trabajadores; se cotiza tras una demo gratuita por WhatsApp.

## Cierre promocional
Bajo la lista: frase corta tipo "¿Tu duda no está aquí?" + botón "Pedir demo por WhatsApp" que usa el mismo enlace del formulario de contacto.

## Detalles técnicos
- Solo se edita el arreglo `questions` y el bloque `#preguntas` en `src/views/PublicLanding.tsx`.
- Se verifica en computador y celular que las preguntas abren y el botón lleva a WhatsApp.

## Pendiente de confirmar
- Plazos de implementación y si la demo es gratuita: se redactarán sin cifras exactas hasta que los confirmes.
