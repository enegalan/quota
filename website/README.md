# Quota website

The official site for Quota, built with Astro (static output), Tailwind CSS 4 and one React island.
Content decisions live in [`docs/`](docs/), starting with
[`04-content-plan.md`](docs/04-content-plan.md).

## Commands

Run these from `website/`. Node 22.23.4 or later is required.

| Command                           | What it does                                                      |
| --------------------------------- | ----------------------------------------------------------------- |
| `npm install`                     | Install dependencies                                              |
| `npm run dev`                     | Dev server at `http://localhost:4321/quota/`                      |
| `npm run build`                   | Production build into `dist/`                                     |
| `npm run preview`                 | Serve `dist/` locally                                             |
| `npm test`                        | Unit tests: allowance maths, changelog parser, provider catalogue |
| `npm run check`                   | Type-check Astro, TypeScript and React                            |
| `npm run format`                  | Format with Prettier (`format:check` to verify)                   |
| `node scripts/check-contrast.mjs` | WCAG contrast of every colour token, light and dark               |
| `node scripts/check-build.mjs`    | After a build: links, assets, canonicals, Open Graph, sitemap     |

## Where things come from

Nothing is typed twice. The build reads the repository and fails when sources disagree.

| Page                  | Source                                                                         |
| --------------------- | ------------------------------------------------------------------------------ |
| `/changelog/`         | `CHANGELOG.md`, parsed on every build (dates, categories, links, anchors kept) |
| `/providers/`         | `src/data/providers.ts`, cross-checked against `PROVIDERS.md` by the build     |
| `/providers/<slug>/`  | `src/data/providers.ts`, one entry per integration in `Integrations/`          |
| Footer, download page | The newest released version in `CHANGELOG.md`                                  |
| Allowance examples    | `src/lib/allowance.ts`, a port of `Sources/Core/AllocationEngine.swift`        |

`src/lib/fixtures/engine-reference.json` was recorded from the real Swift engine. The tests compare
the TypeScript port with it. Regenerate it when the allocation rules change.

## Internationalisation

Every sentence the site shows lives in `src/i18n/messages/en.ts`. Pages and components read it
through `useI18n(Astro)` (`t`, `tr`, `tp`, `link`, `date`). Nothing is typed in a template, and a test
fails when a template keeps hard-coded copy.

- **Dates** are always day/month/year (`03/12/2026`), in every locale. The calculator picks them from a calendar,
  never from typed text.
- **Inline markup** in a message: `**bold**`, `` `code` ``, `==marker==` and `[label](/path/)`. Internal
  paths get the locale prefix and the site base. Placeholders look like `{version}`; a plural is a
  `{ one, other }` pair.
- **Provider words** (summaries, what each one measures, caveats) are in the messages under
  `providers.items.<slug>`. `src/data/providers.ts` keeps only slug, vendor, status and endpoints.
- **The changelog** comes from `CHANGELOG.md`, so its release notes stay in English in every locale.

To add a locale, for example `es`: add it to `src/i18n/locales.ts` and `astro.config.mjs`, copy
`messages/en.ts` to `messages/es.ts` and translate it, register it in `messages/index.ts`, and add the
pages under `src/pages/es/` that re-export the English ones. `npm test` fails until every string exists.

## Design tokens

Colours are CSS variables in `src/styles/global.css`. They follow the system colour scheme
(`prefers-color-scheme`) and become Tailwind utilities such as `bg-surface`, `text-muted`,
`border-line` and `bg-accent`. Components never use raw hex values or `dark:` prefixes.
Interaction states are tokens too (`accent-hover`, `accent-active`, `focus`).

## GitHub Pages

`astro.config.mjs` sets `site: https://enegalan.github.io` and `base: /quota`, with
`trailingSlash: "always"`. Every link goes through `href()` in `src/lib/site.ts`, so the base is
applied in one place.

Nothing deploys yet. When publishing is approved, set Settings > Pages > Source to "GitHub Actions"
and add `.github/workflows/website.yml`:

```yaml
name: Website
on:
  push:
    branches: [main]
    paths: ["website/**", "CHANGELOG.md", "PROVIDERS.md"]
  workflow_dispatch:
permissions:
  contents: read
  pages: write
  id-token: write
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: withastro/action@v6
        with:
          path: website
  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v5
```

The site reads `CHANGELOG.md` and `PROVIDERS.md` from the repository root, so the build needs the
whole checkout, which the workflow above provides.

## Still pending (not decided by the repository)

- **Custom domain.** Change `site`, drop `base`, add `public/CNAME` and redirect the old URLs.
- **Price.** The site never calls Quota free or paid, and the structured data has no `offers`.
- **Licence.** There is no `LICENSE` file, so the site names no licence.
- **Analytics.** None. The site sets no cookies.
- **Notarisation.** Quota 1.5.0 is signed ad hoc and Gatekeeper rejects it, so the install steps
  include "Open Anyway". Update them if the app gets notarised.
- **Provider logos.** Providers appear as text until trademark use is confirmed.
- **Screenshots.** The product view is an illustration with example figures. Replace it with real
  screenshots of the current version, in light and dark.
