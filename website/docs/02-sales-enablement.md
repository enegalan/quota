# Ventas y propuesta de valor

Quota se instala y se usa sin vendedor, así que "sales enablement" aquí significa dar al visitante, y a quien lo recomienda en un hilo o un equipo, todo lo necesario para decidir en una sola visita. Este documento define la audiencia, la propuesta, las objeciones y la prueba disponible.

## Propuesta de valor

Frase base, tomada del README: ¿cuánto de mi cupo restante puedo usar cada día hasta que se renueve?

La alternativa actual es mirar el panel de cada proveedor, que dice cuánto has gastado, no cuánto puedes gastar hoy. Quota convierte consumo, tiempo restante y política de reparto en un número diario en la barra de menús.

## Audiencia y mensaje por perfil

| Perfil | Qué le duele | Mensaje que debe ver |
| --- | --- | --- |
| Desarrollador con una suscripción con límite (Claude Code, Cursor, Codex) | Se queda sin cupo antes de la renovación y no se entera hasta que falla | Sabes hoy cuánto puedes usar para llegar al final del ciclo |
| Desarrollador con varias suscripciones | Cada panel está en un sitio distinto y con un ciclo distinto | Todos los proveedores y cuotas en una sola ventana, cada uno con su renovación |
| Quien quiere repartir el uso (más en semana, menos en fin de semana) | Los paneles no permiten planificar | Pesos por día de la semana y políticas propias por cuota |
| Desarrollador sensible a la privacidad | No quiere dar sus credenciales a un servicio nuevo | Sin cuenta, sin backend, credenciales solo en el Llavero de macOS |
| Contribuidor | Usa un proveedor que Quota no soporta | Cómo escribir un plugin (enlace a DEVELOPMENT.md) |

Fuera de alcance: equipos y empresas con compras centralizadas. Quota es una app local de un solo usuario; la web no debe prometer gestión de equipo.

## Diferenciadores defendibles

Solo se afirma lo que el repositorio demuestra.

1. Responde "cuánto puedo usar hoy", no solo "cuánto he usado". Verificable en el producto.
2. Recalcula sola cuando el proveedor reporta consumo nuevo. Verificable en el producto.
3. Sin backend ni cuenta; los datos se quedan en el Mac, salvo las peticiones que la app hace al propio proveedor (texto del README). Verificable en el código abierto.
4. Código abierto, con plugins para añadir proveedores. Condición: falta el fichero `LICENSE` (ver Huecos en 04-content-plan.md); hasta resolverlo no se escribe "open source" como sello de licencia.

No se compara con competidores por nombre: no hay evidencia fechada y verificada de ninguno. Si se añade una página de alternativas, necesita fuente y fecha por cada línea.

## Dónde Quota no encaja

Decirlo reduce reclamaciones y aumenta confianza:

- Solo macOS 14 o posterior. No hay Windows, Linux ni iOS.
- La app no está en sandbox, por diseño (necesita leer el estado local del proveedor y hacer peticiones de red). Se explica, no se esconde.
- macOS puede bloquear el primer arranque; hay que usar "Abrir igualmente".
- Los proveedores marcados como Planned o Research aún no funcionan.
- Quota no cambia ni aumenta el límite de ningún proveedor; solo ayuda a repartirlo.

## Objeciones y respuestas

| Objeción | Preocupación real | Respuesta | Prueba | Pregunta de salida |
| --- | --- | --- | --- | --- |
| "¿Es seguro darle mis credenciales?" | Robo de tokens | Se guardan solo en el Llavero de macOS, nunca en preferencias, logs ni volcados de diagnóstico | README, sección de privacidad; código abierto para auditarlo | ¿Qué proveedor usas? Te cuento cómo lo conecta |
| "No está firmado / macOS lo bloquea" | Malware | Es el comportamiento esperado en la primera apertura; se resuelve en Ajustes > Privacidad y seguridad > Abrir igualmente | Pasos del README | ¿Quieres los pasos con capturas? |
| "No está en sandbox" | Alcance de permisos | Necesita leer el estado local del proveedor y llamar a su red; el conjunto de permisos se mantiene al mínimo | Fichero `App/Quota.entitlements` | ¿Prefieres revisar el fichero de permisos? |
| "Mi proveedor no está" | Utilidad | Hay ocho integrados; los demás están en la hoja de ruta pública y se puede escribir un plugin | PROVIDERS.md, issues abiertas | ¿Cuál echas en falta? Abre una issue |
| "Ya miro el panel del proveedor" | Estado actual suficiente | El panel dice lo gastado; Quota dice cuánto puedes gastar hoy y avisa antes de quedarte sin cupo | Funciones del README, notificaciones de la versión 1.5.0 | ¿Cuántas veces te has quedado sin cupo antes de renovar? |
| "¿Cuánto cuesta?" | Compromiso | Pendiente de confirmar con el mantenedor | Hueco abierto | n/a |
| "¿Seguirá mantenida?" | Abandono | Versiones frecuentes y changelog público | CHANGELOG.md: 1.4.13 (8 nov), 1.4.14 (1 dic), 1.5.0 (3 dic) | n/a |

## Prueba disponible hoy

- Ocho integraciones implementadas.
- Historial de versiones con fechas.
- Funciones concretas de la versión 1.5.0: notificaciones configurables, historial de uso con gráfica diaria contra el plan, integración con Gemini CLI y Windsurf.

Prueba que no existe y no se debe fabricar: testimonios, número de usuarios o descargas, estrellas, "ahorra X horas", logos de clientes. Si el mantenedor reúne citas reales de usuarios, entran con nombre o con permiso explícito.

## Recursos para quien recomienda Quota

- Párrafo de una línea y de tres líneas listos para copiar (en 04-content-plan.md).
- Imagen Open Graph y capturas descargables.
- Enlace directo a la última versión, que no cambie con cada release (`/releases/latest`).
