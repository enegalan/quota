# SEO

## Starting point

"Quota" is a common word (quota in several languages, plus other brands called Quota). Searching for "Quota" alone will not lead to the app. The website has to win on descriptive searches and on the combined brand ("Quota macOS", "Quota menu bar app"). Until there is a domain of its own, the URL will be `enegalan.github.io/quota/`, which limits initial authority; linking from the GitHub repository is the strongest signal available.

## Search intent and keywords

The variants are hypotheses to validate with Search Console after launch. There is no volume data in the repo, so none is assigned.

| Intent           | Candidate variants                                                                                                                 | URL                                       |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------- |
| Discover the app | "AI usage tracker macOS menu bar", "track AI subscription usage Mac", "AI quota menu bar app"                                      | `/`                                       |
| Specific problem | "how much Claude Code usage left", "Cursor usage limit tracker", "Codex usage limit remaining", "Copilot premium requests tracker" | `/providers/` and one page per provider   |
| Pacing           | "how to pace AI usage until renewal", "daily allowance AI subscription"                                                            | `/how-it-works/`                          |
| Trust            | "AI usage tracker no account", "Mac app Keychain credentials privacy"                                                              | `/privacy/`                               |
| Install          | "Quota macOS download", "Quota app install Open Anyway"                                                                            | `/download/`                              |
| Contribute       | "write plugin AI provider usage", "Quota plugin"                                                                                   | `/docs/plugins/` (link to DEVELOPMENT.md) |

Anti-cannibalisation rule: each URL has a single main topic. The home page does not repeat provider content, it only links to it.

## URL structure

```
/                      home
/how-it-works/         the daily allowance calculation
/providers/            provider table and status
/providers/<slug>/     claude-code, cursor, codex, copilot, gemini-cli, windsurf, antigravity, jetbrains
/download/             installation and requirements
/privacy/              privacy and security
/changelog/            generated from CHANGELOG.md
```

Maximum depth of two clicks from the home page. Provider pages are generated from a single data source (`src/data/providers.ts`) so the status never drifts from `PROVIDERS.md`.

Provider pages are only created for the eight with status "Implemented": Claude Code, Cursor, Codex, GitHub Copilot, Gemini CLI, Windsurf, Antigravity and JetBrains AI Assistant. The rest appear in the table as "Planned" or "Research" without a page of their own, because a page with no product behind it is thin content.

## On-page

- A single H1 per page, with the value proposition on the home page.
- Title of 50 to 60 characters, main concept first. Home page example: `Quota - AI usage pacing in your Mac menu bar`.
- Meta description of 120 to 160 characters, honest: action, topic, value, one detail.
- Descriptive alt text on screenshots. Screenshots must declare width and height to avoid CLS.
- Descriptive internal anchors ("see how Quota calculates the daily allowance"), not "read more".

## Structured data

- Home page: `SoftwareApplication` with `applicationCategory: UtilitiesApplication`, `operatingSystem: macOS 14+`, and `offers` only if the price is confirmed (open gap, see 04-content-plan.md).
- Other pages: `BreadcrumbList`.
- `FAQPage` only on the frequently asked questions section of `/privacy/` and `/download/`, and only if the answers are visible on the page.
- Do not mark up reviews or ratings: there are none.

## Technical notes for GitHub Pages

- `site` and `base` configured in Astro. With a project repository the base is `/quota/`; every link and asset must respect it.
- Sitemap with `@astrojs/sitemap` and a `robots.txt` that references it.
- Absolute canonical URLs, with a consistent trailing slash (`trailingSlash: 'always'`).
- A useful `404.html` with links to the home page and downloads.
- Open Graph image of 1200x630 and Twitter Card tags.
- No client-side JavaScript by default. React islands only where there is real interaction (for example, a daily allowance calculator). Targets: LCP under 2.5 s, INP under 200 ms, CLS under 0.1.
- Self-hosted or system fonts, with `font-display: swap`. Images in AVIF or WebP with `srcset`.
- Languages: launch in English (the README and the providers are in English). If another language is added, use a locale prefix such as `/es/` with correct `hreflang`; do not mix languages in one URL.

## Content that can attract traffic later

In order of expected value, all optional after launch:

1. Guide "How to pace your Claude Code usage until renewal".
2. Equivalent guide for Cursor, Codex and Copilot (one per provider, with real data for each limit).
3. Interactive daily allowance calculator (React island), which also works as a conversion hook.

## Measurement

Sign up for Google Search Console and Bing Webmaster Tools. No cookies or third-party analytics, to stay consistent with the privacy message; if analytics are wanted, use a cookie-free option (for example Plausible or GoatCounter) and declare it in `/privacy/`.
