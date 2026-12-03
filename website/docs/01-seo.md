# SEO

## Punto de partida

"Quota" es una palabra común (cuota, quota en inglés, Quota de otras marcas). Buscar solo "Quota" no llevará a la app. La web debe ganar por búsquedas descriptivas y por la marca combinada ("Quota macOS", "Quota menu bar app"). Hasta que haya dominio propio, la URL será `enegalan.github.io/quota/`, lo que limita la autoridad inicial; el enlazado desde el repositorio de GitHub es la señal más fuerte disponible.

## Intención de búsqueda y palabras clave

Las variantes son hipótesis a validar con Search Console tras el lanzamiento. No hay datos de volumen en el repo, así que no se asigna ninguno.

| Intención | Variantes candidatas (inglés primero) | URL |
| --- | --- | --- |
| Descubrir la app | "AI usage tracker macOS menu bar", "track AI subscription usage Mac", "AI quota menu bar app" | `/` |
| Problema concreto | "how much Claude Code usage left", "Cursor usage limit tracker", "Codex usage limit remaining", "Copilot premium requests tracker" | `/providers/` y una página por proveedor |
| Pacing | "how to pace AI usage until renewal", "daily allowance AI subscription" | `/how-it-works/` |
| Confianza | "AI usage tracker no account", "Mac app Keychain credentials privacy" | `/privacy/` |
| Instalar | "Quota macOS download", "Quota app install Open Anyway" | `/download/` |
| Contribuir | "write plugin AI provider usage", "Quota plugin" | `/docs/plugins/` (enlace a DEVELOPMENT.md) |

Regla anti-canibalización: cada URL tiene un único tema principal. La portada no repite el contenido de proveedores, solo enlaza.

## Estructura de URLs

```
/                      portada
/how-it-works/         el cálculo del cupo diario
/providers/            tabla de proveedores y estado
/providers/<slug>/     claude-code, cursor, codex, copilot, gemini-cli, windsurf, antigravity, jetbrains
/download/             instalación y requisitos
/privacy/              privacidad y seguridad
/changelog/            generado desde CHANGELOG.md
```

Profundidad máxima de dos clics desde la portada. Las páginas de proveedores se generan desde una sola fuente de datos (`src/data/providers.ts`) para no desincronizar el estado con `PROVIDERS.md`.

Solo se crean páginas de proveedor para los ocho con estado "Implemented": Claude Code, Cursor, Codex, GitHub Copilot, Gemini CLI, Windsurf, Antigravity y JetBrains AI Assistant. Los demás aparecen en la tabla como "Planned" o "Research" sin página propia, porque una página sin producto detrás es contenido delgado.

## On-page

- Un único H1 por página, con la propuesta de valor en la portada.
- Título de 50 a 60 caracteres, concepto principal primero. Ejemplo portada: `Quota - AI usage pacing in your Mac menu bar`.
- Meta descripción de 120 a 160 caracteres, honesta: acción, tema, valor, un detalle.
- Texto alternativo descriptivo en capturas. Las capturas deben tener ancho y alto declarados para evitar CLS.
- Anchors internos descriptivos ("ver cómo Quota calcula el cupo diario"), no "leer más".

## Datos estructurados

- Portada: `SoftwareApplication` con `applicationCategory: UtilitiesApplication`, `operatingSystem: macOS 14+`, `offers` solo si el precio está confirmado (hueco abierto, ver 04-content-plan.md).
- Resto de páginas: `BreadcrumbList`.
- `FAQPage` solo en la sección de preguntas frecuentes de `/privacy/` y `/download/`, y solo si las respuestas están visibles en la página.
- No marcar reseñas ni valoraciones: no existen.

## Técnico para GitHub Pages

- `site` y `base` configurados en Astro. Con repositorio de proyecto la base es `/quota/`; todos los enlaces y activos deben respetarla.
- Sitemap con `@astrojs/sitemap` y `robots.txt` que lo referencie.
- URLs canónicas absolutas, con barra final consistente (`trailingSlash: 'always'`).
- Un `404.html` útil con enlaces a portada y descargas.
- Imagen Open Graph de 1200x630 y etiquetas Twitter Card.
- Sin JavaScript en cliente por defecto. Las islas de React solo donde haya interacción real (por ejemplo, una calculadora de cupo diario). Objetivos: LCP bajo 2,5 s, INP bajo 200 ms, CLS bajo 0,1.
- Fuentes autoalojadas o del sistema, con `font-display: swap`. Imágenes en AVIF o WebP con `srcset`.
- Idiomas: lanzar en inglés (el README y los proveedores están en inglés). Si se añade español, usar `/es/` con `hreflang` correcto; no mezclar idiomas en una URL.

## Contenido que puede captar tráfico más adelante

Ordenado por valor esperado, todo opcional tras el lanzamiento:

1. Guía "How to pace your Claude Code usage until renewal".
2. Guía equivalente para Cursor, Codex y Copilot (una por proveedor, con datos reales de cada límite).
3. Calculadora interactiva de cupo diario (isla de React), que además sirve de gancho de conversión.

## Medición

Alta en Google Search Console y Bing Webmaster Tools. Sin cookies ni analítica de terceros por coherencia con el mensaje de privacidad; si se quiere analítica, una opción sin cookies (por ejemplo, Plausible o GoatCounter) y declarada en `/privacy/`.
