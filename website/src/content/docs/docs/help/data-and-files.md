---
title: Data and files
description: Where Quota stores its data, how long history is kept and how to reset everything.
sidebar:
  order: 2
---

Everything Quota knows is stored locally in:

```
~/Library/Application Support/Quota/
```

| File / folder                               | Contents                                           |
| ------------------------------------------- | -------------------------------------------------- |
| `quotas.json`                               | Your quotas: name, provider, limit, policy         |
| `snapshots.json`                            | The latest usage reading per quota                 |
| `timelines.json`                            | Readings over time, at most 5,000 points per limit |
| `allocationPlans.json`                      | The current day-by-day plans                       |
| `dailyusage.json`                           | Usage history: one row per completed day and limit |
| `providers.json`, `installedProviders.json` | Integration accounts, install state and versions   |
| `preferences.json`                          | Your settings                                      |
| `notifications.json`                        | Which alerts were already delivered                |
| `plugins/`                                  | Installed integrations                             |
| `plugin-logs/`                              | Integration logs                                   |

Files are written atomically. If one is ever unreadable, Quota sets it aside with a `.corrupt` suffix instead of overwriting it.

Credentials are **not** stored here. Quota reads them from where each tool keeps them. See [Privacy & security](/quota/docs/help/privacy/).

## Resetting Quota

There is no in-app reset. To start from scratch:

1. Quit Quota.
2. Delete `~/Library/Application Support/Quota/`.
3. Open Quota again.

Deleting a single quota (**Remove Quota**) removes its readings and plan.
