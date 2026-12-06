# Content plan

Synthesis of 01, 02 and 03. It defines which pages exist, what each section carries and which decisions remain open.

## Pages

| Page                     | Goal                                                               | Main action               | Content source                        |
| ------------------------ | ------------------------------------------------------------------ | ------------------------- | ------------------------------------- |
| `/`                      | The visitor understands Quota in ten seconds and downloads         | Download                  | README                                |
| `/how-it-works/`         | Explain the daily allowance, the weights per day and the renewal   | Download                  | README, spec/0001-definition.md       |
| `/providers/`            | Provider table with status                                         | Download or open an issue | PROVIDERS.md                          |
| `/providers/<slug>/` (8) | What Quota measures for that provider and how to connect it        | Download                  | PROVIDERS.md, `Integrations/<slug>/`  |
| `/download/`             | Requirements, installation in three steps, fix for the macOS block | Download                  | README                                |
| `/privacy/`              | Credentials, local data, permissions, frequently asked questions   | Download                  | README, `App/Quota.entitlements`      |
| `/changelog/`            | Version history                                                    | None                      | CHANGELOG.md, generated at build time |
| External link            | Plugins and contributing                                           | Go to DEVELOPMENT.md      | DEVELOPMENT.md                        |

## Home page, section by section

1. **Header**: logo (`art/logo.png`), links to How it works, Providers, Privacy, GitHub and a Download button.
2. **Hero**: headline, one-sentence subtitle, Download button with "macOS 14 or later, Apple Silicon and Intel", menu bar screenshot.
3. **Problem**: provider dashboards say what was spent; Quota says what you can spend today.
4. **How it works**: the three steps from the README (connect, calculate, look at the menu bar).
5. **Features**: six cards (daily allowance in the menu bar, automatic pacing, several subscriptions, usage calendar, custom policies, hands-off updates). To these are added the 1.5.0 news: configurable macOS notifications and usage history with a daily chart.
6. **Providers**: logos or names of the eight built-in ones and a link to the full table.
7. **Calculator** (React island, optional in the first version): quota, current usage and renewal date give the daily allowance.
8. **Privacy**: four bullets, with a link to `/privacy/`.
9. **Where it does not fit**: three honest lines (macOS only, not sandboxed, first launch).
10. **Open and contributable**: link to the repository and to the plugin guide.
11. **Closing**: second Download button.
12. **Footer**: GitHub, changelog, issues, current version.

## Base texts (draft)

Headline: _How much of your AI quota can you use today?_

Subtitle: _Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you reach the renewal date without running out._

One line to share: _Quota shows how much of your AI subscription you can use each day until it renews, right in the macOS menu bar._

Three lines to share: _Quota is a native macOS menu bar app. It reads your usage from Claude Code, Cursor, Codex, Copilot, Gemini CLI, Windsurf, Antigravity and JetBrains AI, and works out your daily allowance until renewal. No account, no backend; credentials stay in the macOS Keychain._

Home page meta description (148 characters): _Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you never run out before renewal. No account needed._

## Assets needed

| Asset                                                           | Status                   | Note                                                                    |
| --------------------------------------------------------------- | ------------------------ | ----------------------------------------------------------------------- |
| Logo                                                            | Exists, `art/logo.png`   | Needs an SVG or transparent-background version for the header           |
| Screenshots of the menu bar, popover, calendar and quota detail | Missing                  | Must be taken on a current version (1.5.0), in light and dark mode      |
| Open Graph image 1200x630                                       | Missing                  | Derived from the logo and a screenshot                                  |
| Provider logos or names                                         | Missing                  | Use text unless brand permission is given; review each provider's terms |
| App icon and favicon                                            | `App/AppIcon.png` exists | Generate a favicon                                                      |

## Gaps that need a maintainer decision

1. **Licence.** There is no `LICENSE` file in the repository, but the README says "open source". Without a licence it is not legally so. One must be chosen before the message is published.
2. **Price.** The repository does not say whether Quota is always free. Until confirmed, the website does not write "free" or mark `offers` in the structured data.
3. **Domain.** The GitHub Pages URL is enough to start, but a domain of its own improves SEO and brand. If one is bought later, the Astro base changes and the old URLs need redirects.
4. **Language.** Proposal: English only at launch, with a localised version under a locale prefix later.
5. **Signing and notarisation.** The README implies the app is not notarised (the user has to click "Open Anyway"). If notarisation is planned, the installation section changes; decide how much to promise.
6. **Third-party marks.** Confirm whether the names and logos of Claude, Cursor, Codex, Copilot and the others may be used, and add a notice that Quota is not affiliated with or endorsed by them.
7. **Analytics.** GoatCounter on the website for anonymous page views. The app stays without analytics. Not mentioned on `/privacy/` (that page is about the app).
8. **Download link.** Point to `releases/latest` or resolve the `.zip` by architecture. With a static site, the safe choice is `releases/latest` plus text explaining which to pick (`arm64` for Apple Silicon, `x86_64` for Intel).

## Content risks

- Provider status that goes stale: mitigated by generating everything from one data source and checking it against PROVIDERS.md in CI.
- Promising integrations that break when a provider changes: each provider page carries a "last verified" date.
- Privacy claims: each one must correspond to something the code does today. Review before publishing.

## Next step

With these gaps resolved (or explicitly accepted), create the Astro project in `website/`: Astro, `@astrojs/react`, Tailwind, `@astrojs/sitemap`, a GitHub Actions workflow for Pages, and a build that generates `/providers/` and `/changelog/` from PROVIDERS.md and CHANGELOG.md.
