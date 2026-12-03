---
title: Architecture
description: Quota's modules, how data flows from a provider to the menu bar, and where things live.
sidebar:
  order: 2
---

## Modules

| Module              | Role                                                                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| **Core**            | Pure domain logic: quotas, periods, limits, allocation policies and the allocation engine, notification rules. No UI, no I/O.              |
| **PluginKit**       | The wire contract between the app and integrations. Depends only on Foundation. Published as a library.                                    |
| **ProviderSupport** | Helpers for writing integrations: the serve loop, credential resolution, Keychain and file readers, HTTP, logging. Published as a library. |
| **Platform**        | Storage, the plugin host and installer, sync scheduling, notifications delivery, update checks. Depends on Core and PluginKit.             |
| **App**             | The SwiftUI app: menu bar item, popover, main window, settings.                                                                            |

Each provider lives in `Integrations/<id>/` as **its own Swift package**, depending only on `PluginKit` and `ProviderSupport`. It can't reach into the app.

## From a provider to the menu bar

1. **Schedule**: a timer checks every minute which integrations are due (or the user refreshes, opens the popover, or the network returns).
2. **Host**: the app launches the integration's executable and talks to it over [the plugin protocol](/quota/docs/developers/plugin-protocol/): `describe` → `connect` → `fetchUsage`, then shuts it down.
3. **File**: the reading is validated and stored as a snapshot and timeline points (`~/Library/Application Support/Quota/`).
4. **Plan**: the allocation engine (`Core/AllocationEngine.swift`) rebuilds the plan for every quota watching that limit.
5. **Present**: the menu bar label, popover and window re-render. Notification rules are evaluated.

If a reading reports a new window, the old cycle is closed into usage history and the quota adopts the new period.

## Design principles

Native, lightweight, local-first, automatic, plugin-based and low-noise. The product specification lives in [`spec/`](https://github.com/enegalan/quota/tree/main/spec).
