---
title: Windsurf
description: How Quota reads the plan Windsurf caches locally, fully offline.
sidebar:
  order: 7
---

:::caution[Unofficial]
Quota reads the plan Windsurf caches locally in its editor state. No network request is made.
:::

## Limits

| Limit          | Menu bar | Plannable |
| -------------- | -------- | --------- |
| Daily          | `1d`     | No        |
| Weekly         | `1w`     | Yes       |
| Prompt credits |          | Yes       |

## Where Quota reads

`~/Library/Application Support/Windsurf/User/globalStorage/state.vscdb`. These are the values Windsurf cached the last time it was open, so they're only as fresh as Windsurf's own cache.

## Troubleshooting

- **No usage**: open Windsurf, sign in and let it load your plan, then **Refresh**.
