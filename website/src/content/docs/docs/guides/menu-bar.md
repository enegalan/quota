---
title: Menu bar and popover
description: What the menu bar item shows, and everything in the usage overview popover.
sidebar:
  order: 1
---

## The menu bar item

Quota shows one entry per integration, separated by `|`. Each entry has the integration's logo (or name) followed by its figures, separated by `–`:

```
[logo] 4% / 21% – 1w 38% | [logo] 5h 12%
```

- **Daily quota**: today's used and planned share, e.g. `4% / 21%`.
- **Available limits**: the provider's limits with their short label, e.g. `1w 38%` or `5h 12%`.

A dash `—` means the value isn't known yet. With no integration connected the item reads `Quota · —`.

Everything here is configurable in [Settings › Menu Bar](/quota/docs/guides/settings/#menu-bar): logos or names, which figures to show, the value style (_Used and total_, _Used only_ or _Remaining only_), and which integrations and limits appear. To put a specific quota first, **pin** it.

## The popover

Click the menu bar item to open **Usage overview**. It has one card per integration with:

- the **account** it's signed in as (or _Not connected_)
- each **limit**: `% used`, a bar, and when it resets (_"Resets …"_)
- each **quota**: `used / planned today` and `… remaining today`, plus a **Show** button that pins it to the menu bar
- when it was **updated**, e.g. _"Updated 1 min ago."_

If the last refresh failed, the card says so and keeps showing the last good reading: _"Refresh failed. Showing the last available reading."_

**Reorder cards** by dragging them, or right-click › **Move up** / **Move down**. The menu bar follows the same order.

At the bottom: **Open** (the main window), **Refresh**, and **Quit**.

## Keep it in the menu bar

Turn on **Keep Quota running in the menu bar when closed** in Settings (off by default). Closing Quota then hides its windows and Dock icon, but it keeps running in the menu bar. Use **Quit** in the popover to exit completely.
