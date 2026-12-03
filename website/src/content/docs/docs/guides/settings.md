---
title: Settings
description: Every setting in Quota, what it does and its default.
sidebar:
  order: 4
---

Open Settings from the sidebar or with <kbd>⌘</kbd><kbd>,</kbd>.

## Startup

| Setting                 | Default |                                                                                                                                   |
| ----------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------- |
| **Open Quota at login** | Off     | Quota opens automatically when you sign in to your Mac. If macOS needs your approval, Quota offers **Open Login Items Settings**. |

## Menu Bar

| Setting                                            | Default        |                                                                                 |
| -------------------------------------------------- | -------------- | ------------------------------------------------------------------------------- |
| **Keep Quota running in the menu bar when closed** | Off            | Closing Quota hides its windows and Dock icon. Use **Quit** to exit completely. |
| **Show integration logos**                         | On             | Logos instead of names in the menu bar.                                         |
| **Show daily quota**                               | On             | Today's used / planned share for each quota.                                    |
| **Show available limits**                          | Off            | The provider's limits, such as `5h` or `1w`.                                    |
| **Show values**                                    | Used and total | _Used and total_, _Used only_ or _Remaining only_.                              |

At least one of **Show daily quota** and **Show available limits** stays on.

## Integration Limits

For each integration, choose:

- **Show in menu bar**: whether the integration appears at all. At least one must stay.
- **Daily quotas**: which of its quotas to show.
- **Available limits**: which limits to show.
- **Unavailable limits**: limits your plan may not have, or that were missing from the latest update. Selected ones show a dash until data arrives.

## Notifications

| Setting                                   | Default     |
| ----------------------------------------- | ----------- |
| **Enable notifications**                  | On          |
| **Limit reached**                         | On          |
| **Sign-in required**                      | On          |
| **Today's share nearly spent**            | Off         |
| **Warn when N% of today's share is left** | 10% (1–50%) |

See [Notifications](/quota/docs/guides/notifications/).

## Refresh

For each connected integration, choose how often Quota asks for new usage: **Default** (5 minutes for every current integration), **1 minute**, **5 minutes**, **15 minutes**, **30 minutes** or **1 hour**.

Quota adds a little random jitter, backs off after failures (up to an hour), and pauses background refresh in Low Power Mode. Opening the popover or pressing <kbd>⌘</kbd><kbd>R</kbd> always refreshes.

## Updates

| Setting                             | Default |                                                                                                                                       |
| ----------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| **Check for updates automatically** | On      | Checks GitHub about once a day. When a newer version exists, the release page opens once. Nothing is downloaded or installed for you. |

**Check Now** checks immediately, and **Open Download Page** opens the latest release.
