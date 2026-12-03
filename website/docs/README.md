# Análisis de contenido de la web de Quota

Estos documentos deciden qué información lleva la web oficial (issue #61) antes de escribir una sola línea de código. Cada uno aplica una lente distinta.

| Documento | Lente | Pregunta que responde |
| --- | --- | --- |
| [01-seo.md](01-seo.md) | SEO | ¿Qué busca la gente y qué URL responde a cada búsqueda? |
| [02-sales-enablement.md](02-sales-enablement.md) | Ventas | ¿Quién es el usuario, qué objeciones tiene y qué prueba podemos darle? |
| [03-marketing-psychology.md](03-marketing-psychology.md) | Psicología | ¿Cómo ordenamos y redactamos para que descargue sin manipular? |
| [04-content-plan.md](04-content-plan.md) | Síntesis | ¿Qué páginas, secciones y textos entran, y qué falta decidir? |

## Fuentes de verdad

Todo lo que afirme la web sale de `README.md`, `PROVIDERS.md`, `CHANGELOG.md` y `Integrations/`. No se inventan cifras (usuarios, descargas, estrellas, ahorro). Si un dato no está en el repo, aparece en "Huecos" de 04-content-plan.md.

## Decisiones ya tomadas

- Sitio estático, sin backend.
- Astro con islas de React y Tailwind, salida estática para GitHub Pages.
- Código en `website/`, análisis en `website/docs/`.
- Despliegue en GitHub Pages.
