# Sales and value proposition

Quota is installed and used without a salesperson, so "sales enablement" here means giving the visitor, and whoever recommends it in a thread or a team, everything needed to decide in a single visit. This document defines the audience, the proposition, the objections and the proof available.

## Value proposition

Base sentence, taken from the README: how much of my remaining quota can I use each day until it renews?

The current alternative is to look at each provider's dashboard, which says how much you have spent, not how much you can spend today. Quota turns consumption, remaining time and distribution policy into a daily number in the menu bar.

## Audience and message by profile

| Profile                                                                | What hurts                                                            | Message they should see                                           |
| ---------------------------------------------------------------------- | --------------------------------------------------------------------- | ----------------------------------------------------------------- |
| Developer with a capped subscription (Claude Code, Cursor, Codex)      | Runs out of quota before the renewal and only finds out when it fails | You know today how much you can use to reach the end of the cycle |
| Developer with several subscriptions                                   | Each dashboard is in a different place with a different cycle         | All providers and quotas in one window, each with its own renewal |
| Someone who wants to spread usage (more on weekdays, less at weekends) | Dashboards do not allow planning                                      | Weights per day of the week and custom policies per quota         |
| Privacy-conscious developer                                            | Does not want to hand credentials to a new service                    | No account, no backend, credentials only in the macOS Keychain    |
| Contributor                                                            | Uses a provider Quota does not support                                | How to write a plugin (link to DEVELOPMENT.md)                    |

Out of scope: teams and companies with centralised purchasing. Quota is a local single-user app; the website must not promise team management.

## Defensible differentiators

Only what the repository demonstrates is claimed.

1. It answers "how much can I use today", not just "how much have I used". Verifiable in the product.
2. It recalculates by itself when the provider reports new usage. Verifiable in the product.
3. No backend or account; data stays on the Mac, except for the requests the app makes to the provider itself (README wording). Verifiable in the open source code.
4. Open source, with plugins to add providers. Condition: the `LICENSE` file is missing (see Gaps in 04-content-plan.md); until that is resolved, "open source" is not written as a licence badge.

Quota is not compared with competitors by name: there is no dated, verified evidence for any of them. If an alternatives page is added, every line needs a source and a date.

## Where Quota does not fit

Saying so reduces complaints and increases trust:

- macOS 14 or later only. No Windows, Linux or iOS.
- The app is not sandboxed, by design (it needs to read the provider's local state and make network requests). This is explained, not hidden.
- macOS may block the first launch; the user has to choose "Open Anyway".
- Providers marked Planned or Research do not work yet.
- Quota does not change or raise any provider's limit; it only helps spread it out.

## Objections and answers

| Objection                                  | Real concern            | Answer                                                                                                      | Proof                                                       | Exit question                                              |
| ------------------------------------------ | ----------------------- | ----------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- | ---------------------------------------------------------- |
| "Is it safe to give it my credentials?"    | Token theft             | They are stored only in the macOS Keychain, never in preferences, logs or diagnostic dumps                  | README privacy section; open source so it can be audited    | Which provider do you use? I will tell you how it connects |
| "It is not signed / macOS blocks it"       | Malware                 | It is the expected behaviour on first open; it is resolved in Settings > Privacy & Security > Open Anyway   | README steps                                                | Do you want the steps with screenshots?                    |
| "It is not sandboxed"                      | Scope of permissions    | It needs to read the provider's local state and call its network; the permission set is kept to the minimum | `App/Quota.entitlements` file                               | Would you rather review the entitlements file?             |
| "My provider is not there"                 | Usefulness              | Eight are built in; the rest are on the public roadmap and a plugin can be written                          | PROVIDERS.md, open issues                                   | Which one do you miss? Open an issue                       |
| "I already look at the provider dashboard" | Current state is enough | The dashboard says what was spent; Quota says how much you can spend today and warns you before you run out | README features, version 1.5.0 notifications                | How many times have you run out of quota before renewing?  |
| "How much does it cost?"                   | Commitment              | Pending confirmation from the maintainer                                                                    | Open gap                                                    | n/a                                                        |
| "Will it stay maintained?"                 | Abandonment             | Frequent releases and a public changelog                                                                    | CHANGELOG.md: 1.4.13 (8 Nov), 1.4.14 (1 Dec), 1.5.0 (3 Dec) | n/a                                                        |

## Proof available today

- Eight implemented integrations.
- Version history with dates.
- Concrete features of version 1.5.0: configurable notifications, usage history with a daily chart against the plan, Gemini CLI and Windsurf integration.

Proof that does not exist and must not be fabricated: testimonials, number of users or downloads, stars, "saves X hours", customer logos. If the maintainer gathers real user quotes, they go in with a name or with explicit permission.

## Resources for people who recommend Quota

- One-line and three-line blurbs ready to copy (in 04-content-plan.md).
- Open Graph image and downloadable screenshots.
- Direct link to the latest release that does not change with each release (`/releases/latest`).
