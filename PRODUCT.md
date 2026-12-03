# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

The design surface is the Quota website in `website/`. The product it presents is a native macOS application, so native-platform guidance for iOS or Android does not apply.

## Users

Developers who pay for one or more AI coding tools (Claude Code, Cursor, Codex, GitHub Copilot, Windsurf, Antigravity, JetBrains AI and similar) and work on a Mac. Their situation: each subscription has a monthly or weekly limit, and they want to reach the renewal date without running out and without surprises. Their job: know how much they can use today. Confirmed by the maintainer on 2026-12-03.

## Product Purpose

Quota is a native macOS menu bar application. It reads usage from each AI provider, works out how much is left, and spreads it over the days until renewal, so today's allowance is visible in the menu bar. Success is reaching the renewal date with allowance to spare, without having to do any arithmetic.

## Positioning

Daily allowance until renewal. Quota is a pacing and planning tool, not a usage dashboard: providers say what has been spent, Quota says what can be spent today. Confirmed by the maintainer on 2026-12-03. Local-first privacy is supporting evidence, not the lead.

## Operating Context

- macOS 14 or later, Apple Silicon (`arm64`) and Intel (`x86_64`).
- Distributed as ZIP files with SHA-256 checksums on GitHub Releases (`enegalan/quota`), built by `.github/workflows/release.yml`.
- Quota 1.5.0 is signed ad hoc and not notarised, so macOS blocks the first launch until the user chooses Open Anyway in System Settings > Privacy & Security.
- Not sandboxed: it reads provider apps' local state and makes network requests on the user's behalf.
- The app has a menu bar item and a management window. Each provider integration is a small plugin package inside the app bundle.
- The website is static, served from GitHub Pages under `/quota/`.

## Capabilities and Constraints

- Daily allowance in the menu bar; automatic pacing; several subscriptions at once; a usage calendar; custom weekday policies (even, weekly weights, custom per date); usage history chart (1.5.0); optional macOS notifications (1.5.0).
- Integrations: Claude Code, Cursor, OpenAI Codex CLI, GitHub Copilot, Windsurf, Antigravity and JetBrains AI read real usage. Gemini CLI ships in 1.5.0 as experimental and has no usage source of its own.
- Several provider endpoints are undocumented and can change without notice.
- Only limits whose window lasts at least a week can become quotas.
- The app makes two kinds of network request: provider usage requests and a daily update check against the GitHub API.
- All project content is written in English.
- Undecided, so no copy may imply an answer: price, licence (the repository has no `LICENSE` file), custom domain, notarisation, permission to use provider names and logos beyond plain text, analytics (the site uses none).

## Brand Commitments

- Name: Quota.
- Assets: `art/logo.png` (hourglass with wordmark, transparent background) and `App/AppIcon.png`.
- Provider names appear as plain text until trademark use is confirmed, with a statement that Quota is not affiliated with or endorsed by any provider.

## Evidence on Hand

- `CHANGELOG.md`: 39 releases since 0.1.0 (2026-09-26), latest 1.5.0 (2026-12-03).
- Public GitHub Releases with checksums; the 1.5.0 bundle was inspected.
- Source for every integration in `Integrations/`, the allocation engine in `Sources/Core/`, and product specs in `spec/`.
- Absent, and not to be fabricated: real screenshots of the current version, user or download counts, testimonials, reviews, benchmarks and pricing.

## Product Principles

1. Lead with what can be used today, not with what has been used.
2. Every claim must trace to a file or behaviour in the repository.
3. Say plainly where Quota falls short: unofficial integrations, undocumented endpoints, no notarisation, no sandbox.
4. Persuade by showing the product. No urgency, scarcity, invented social proof or pre-ticked choices.
5. Keep data local. Quota has no account and no backend of its own.

## Accessibility & Inclusion

WCAG 2.2 AA is required (confirmed 2026-12-03): 4.5:1 text contrast, 3:1 for controls and focus indicators, visible keyboard focus, full keyboard operation and respect for `prefers-reduced-motion`. Colour is never the only signal for status or data. Follow the system light or dark preference.
