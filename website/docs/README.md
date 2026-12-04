# Quota website content analysis

These documents decide what information the official website carries (issue #61) before a single line of code is written. Each one applies a different lens.

| Document                                                 | Lens       | Question it answers                                                             |
| -------------------------------------------------------- | ---------- | ------------------------------------------------------------------------------- |
| [01-seo.md](01-seo.md)                                   | SEO        | What do people search for, and which URL answers each search?                   |
| [02-sales-enablement.md](02-sales-enablement.md)         | Sales      | Who is the user, what objections do they have, and what proof can we give them? |
| [03-marketing-psychology.md](03-marketing-psychology.md) | Psychology | How do we order and word the page so people download without being manipulated? |
| [04-content-plan.md](04-content-plan.md)                 | Synthesis  | Which pages, sections and texts go in, and what is still undecided?             |

## Sources of truth

Everything the website claims comes from `README.md`, `PROVIDERS.md`, `CHANGELOG.md` and `Integrations/`. No figures are invented (users, downloads, stars, savings). If a fact is not in the repository, it appears under "Gaps" in 04-content-plan.md.

## Decisions already made

- Static site, no backend.
- Astro with React islands and Tailwind, static output for GitHub Pages.
- Code in `website/`, analysis in `website/docs/`.
- Deployment on GitHub Pages.
