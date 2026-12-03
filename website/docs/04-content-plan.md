# Plan de contenido

Síntesis de 01, 02 y 03. Define qué páginas existen, qué lleva cada sección y qué decisiones siguen abiertas.

## Páginas

| Página | Objetivo | Acción principal | Fuente del contenido |
| --- | --- | --- | --- |
| `/` | Que el visitante entienda Quota en diez segundos y descargue | Download | README |
| `/how-it-works/` | Explicar el cupo diario, los pesos por día y la renovación | Download | README, spec/0001-definition.md |
| `/providers/` | Tabla de proveedores con estado | Descargar o abrir una issue | PROVIDERS.md |
| `/providers/<slug>/` (8) | Qué mide Quota de ese proveedor y cómo conectarlo | Download | PROVIDERS.md, `Integrations/<slug>/` |
| `/download/` | Requisitos, instalación en tres pasos, solución del bloqueo de macOS | Descargar | README |
| `/privacy/` | Credenciales, datos locales, permisos, preguntas frecuentes | Download | README, `App/Quota.entitlements` |
| `/changelog/` | Historial de versiones | Ninguna | CHANGELOG.md, generado en el build |
| Enlace externo | Plugins y contribución | Ir a DEVELOPMENT.md | DEVELOPMENT.md |

## Portada, sección por sección

1. **Cabecera**: logo (`art/logo.png`), enlaces a Cómo funciona, Proveedores, Privacidad, GitHub y botón Download.
2. **Hero**: titular, subtítulo de una frase, botón Download con "macOS 14 o posterior, Apple Silicon e Intel", captura de la barra de menús.
3. **Problema**: los paneles de los proveedores dicen lo gastado; Quota dice lo que puedes gastar hoy.
4. **Cómo funciona**: los tres pasos del README (conectar, calcular, mirar la barra de menús).
5. **Funciones**: seis tarjetas (cupo diario en la barra de menús, pacing automático, varias suscripciones, calendario de uso, políticas personalizadas, actualizaciones sin intervención). A estas se suman las novedades de la 1.5.0: avisos de macOS configurables e historial de uso con gráfica diaria.
6. **Proveedores**: logos o nombres de los ocho integrados y enlace a la tabla completa.
7. **Calculadora** (isla de React, opcional en la primera versión): cupo, uso actual y fecha de renovación dan el cupo diario.
8. **Privacidad**: cuatro viñetas, con enlace a `/privacy/`.
9. **Dónde no encaja**: tres líneas honestas (solo macOS, no sandbox, primer arranque).
10. **Abierto y contribuible**: enlace al repositorio y a la guía de plugins.
11. **Cierre**: segundo botón Download.
12. **Pie**: GitHub, changelog, issues, versión actual.

## Textos base (borrador, en inglés)

Titular: *How much of your AI quota can you use today?*

Subtítulo: *Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you reach the renewal date without running out.*

Una línea para compartir: *Quota shows how much of your AI subscription you can use each day until it renews, right in the macOS menu bar.*

Tres líneas para compartir: *Quota is a native macOS menu bar app. It reads your usage from Claude Code, Cursor, Codex, Copilot, Gemini CLI, Windsurf, Antigravity and JetBrains AI, and works out your daily allowance until renewal. No account, no backend; credentials stay in the macOS Keychain.*

Meta descripción de portada (148 caracteres): *Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you never run out before renewal. No account needed.*

## Activos necesarios

| Activo | Estado | Nota |
| --- | --- | --- |
| Logo | Existe, `art/logo.png` | Falta versión SVG o con fondo transparente para la cabecera |
| Capturas de la barra de menús, popover, calendario, detalle de cuota | Faltan | Hay que hacerlas en una versión actual (1.5.0), en modo claro y oscuro |
| Imagen Open Graph 1200x630 | Falta | Derivada del logo y una captura |
| Logos o nombres de proveedores | Faltan | Usar texto salvo permiso de marca; revisar términos de cada proveedor |
| Icono de la app y favicon | Existe `App/AppIcon.png` | Generar favicon |

## Huecos que necesitan decisión del mantenedor

1. **Licencia.** No hay fichero `LICENSE` en el repositorio, pero el README dice "open source". Sin licencia, legalmente no lo es. Hay que elegir una antes de publicar el mensaje.
2. **Precio.** El repositorio no dice si Quota es gratis siempre. Hasta confirmarlo, la web no escribe "free" ni marca `offers` en los datos estructurados.
3. **Dominio.** Con la URL de GitHub Pages bastaría para empezar, pero un dominio propio mejora SEO y marca. Si se compra más adelante, la base de Astro cambia y las URLs antiguas necesitan redirección.
4. **Idioma.** Propuesta: solo inglés al lanzar, con español en `/es/` después.
5. **Firma y notarización.** El README implica que la app no está notarizada (hay que pulsar "Abrir igualmente"). Si se prevé notarizar, la sección de instalación cambia; hay que decidir cuánto se promete.
6. **Marcas de terceros.** Confirmar si se pueden usar los nombres y logos de Claude, Cursor, Codex, Copilot y demás, y añadir un aviso de que Quota no está afiliada ni respaldada por ellos.
7. **Analítica.** Sin analítica, o una opción sin cookies, declarada en `/privacy/`.
8. **Enlace de descarga.** Apuntar a `releases/latest` o resolver el `.zip` según arquitectura. Con sitio estático, lo seguro es `releases/latest` más texto que explique cuál elegir (`arm64` para Apple Silicon, `x86_64` para Intel).

## Riesgos de contenido

- Estado de proveedores que se queda viejo: se mitiga generando todo desde una fuente de datos y comprobándola contra PROVIDERS.md en CI.
- Prometer integraciones que fallan por cambios del proveedor: la página de cada proveedor lleva fecha de "última verificación".
- Afirmaciones de privacidad: cada una debe corresponder a algo que el código haga hoy. Revisar antes de publicar.

## Siguiente paso

Con estos huecos resueltos (o asumidos explícitamente), se crea el proyecto Astro en `website/`: Astro, `@astrojs/react`, Tailwind, `@astrojs/sitemap`, flujo de GitHub Actions para Pages y un build que genere `/providers/` y `/changelog/` desde PROVIDERS.md y CHANGELOG.md.
