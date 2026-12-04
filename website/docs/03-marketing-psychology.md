# Psychology applied to the website

Guiding principle: persuade by showing the product, not by applying pressure. Quota is free to install and open source according to the README, so there is no legitimate basis for urgency or scarcity, and neither is used.

## Models that apply and how

| Model                                                       | Application on the website                                                                                                        | Where                                 |
| ----------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- |
| Jobs to Be Done                                             | Quota is hired to "reach the renewal without running out of quota", not to "see charts". The headline talks about the outcome     | Home page headline                    |
| Contrast                                                    | Before: a dashboard that says "you have used 62%". After: "today you can use X". Show both sides                                  | "Problem" and "How it works" sections |
| Activation and friction (Fogg: motivation, ability, prompt) | One main action: download. Installation instructions in three steps, with the fix for the macOS block already included            | Home page and `/download/`            |
| Hick's law                                                  | One main button per screen, navigation of five links or fewer                                                                     | Header                                |
| Goal-gradient effect                                        | The three numbered steps of "How it works" show the short path                                                                    | Home page                             |
| IKEA effect                                                 | Interactive calculator where the visitor enters their quota and renewal date and sees their daily allowance                       | React island                          |
| Pratfall effect (a small flaw builds trust)                 | "Where Quota does not fit" section: macOS only, not sandboxed, first-launch block                                                 | `/download/` and `/privacy/`          |
| Regret aversion                                             | Remove the fear before downloading: no account, no confirmed payment as a requirement, uninstalled by dragging the app to the bin | Near the download button              |
| Status quo bias                                             | Show that switching is cheap: no migration, connect one provider and it works                                                     | Installation steps                    |
| Availability heuristic                                      | Real screenshots of the menu bar and the calendar make it easy to imagine using it                                                | Product section                       |
| Mere exposure and reciprocity                               | Useful, free content (pacing guides, calculator) that asks for no data in return                                                  | Future content                        |
| Authority                                                   | Open source, version history and a public changelog as signs of seriousness. No invented badges                                   | Footer and `/changelog/`              |

## Models that are discarded

- Scarcity and urgency: there is no countdown and no real offer.
- Quantitative social proof: there are no verified figures. No counters and no "thousands of users".
- Price anchoring and decoys: there are no plans (to be confirmed).
- Zeigarnik effect and artificial open loops: there is no form or sign-up.
- Dark patterns of any kind: pop-ups, pre-ticked boxes, forced email capture.

## Home page order (AIDA)

1. Attention: headline with the product's question and a screenshot of the menu bar.
2. Interest: three lines on the problem (dashboards say what was spent, not what you can spend).
3. Desire: how it works in three steps, six features with their benefit, eight supported providers.
4. Action: download button repeated at the end, with the requirements next to it (macOS 14 or later).

Trust is placed before the second appearance of the button: privacy in four bullets (Keychain, no account, no backend, local data).

## Writing principles

- Benefit before feature: "You know how much you can use today" before "pacing calculation".
- Exact, verifiable numbers; no "up to" or "faster".
- Short sentences, active voice, one topic per paragraph.
- No generated-text tics: "not X, but Y" contrasts, lists of three out of habit, grandiose closers.
- Every claim can be traced to a file in the repository.

## Hypotheses to test after launch

Written so they can be refuted, with a metric and a direction:

1. Placing the menu bar screenshot above the fold will increase clicks on "Download" compared with a headline without an image. Metric: download clicks per visit.
2. Including the fix for the macOS block next to the button will reduce "won't open" issues. Metric: issues on that topic per release.
3. The interactive calculator will make more visitors reach the download page. Metric: percentage of sessions with the calculator that go on to `/download/`.

Without cookie-based analytics, measurement will use anonymous counters (see 01-seo.md) and the download count from GitHub Releases.
