---
title: The Quota window
description: Quotas, the quota detail view, calendar, usage history and keyboard shortcuts.
sidebar:
  order: 2
---

Open it from the popover (**Open**) or with <kbd>⌘</kbd><kbd>O</kbd>. The sidebar has three sections: **Quotas**, **Integrations** and **Settings**.

## Quotas

The list shows each quota with its % used, its limit and account, and a bar. Right-click a quota to **Refresh**, **Pin to Menu Bar** or **Delete Quota**.

Select a quota to see its detail.

### Header

The quota's name (click the pencil to **Rename**), the limit it watches and the account.

### Allowance

How much of the whole limit is used and how much remains.

### Today

**Planned**, **Used** and **Remaining** for today. [How these are calculated](/quota/docs/concepts/how-it-works/#todays-allowance).

### Usage history

A daily bar chart of **measured usage** against **the day's share**. Days that went over the plan are drawn in orange. Select a day to see `used / planned`.

- Each completed day is recorded once it ends, with the plan it started with.
- Days Quota couldn't observe (for example the Mac was off) are **gaps**, never zeros. Days observed only partly are labelled _"At least"_.
- The caption shows your average per day, how many days were measured, and when Quota started watching.

### Outlook

How many days remain and when the limit resets.

### Calendar

A month view of the plan. **Today**, the **Selected** day and days **Outside period** are marked. Select a day to see its **Planned**, **Used** and **Remaining**, and click it again to clear. Navigate with the arrows or **Choose month**.

### Policy

Change the [policy](/quota/docs/concepts/policies/) and click **Save Policy**.

### Removing a quota

**Remove Quota** deletes the quota with its readings and plan. This can't be undone.

## Integrations

Search, install, connect and update integrations. They're grouped as **Connected**, **Installed** and **Available**. Actions:

- **Install** / **Uninstall**
- **Connect** / **Reconnect** (when sign-in is required or has expired) / **Disconnect**
- **Update**, or **Update All** in the toolbar

Uninstalling an integration keeps your quotas and their last readings. They just stop updating.

Click an integration to open its detail. It shows its status, account, last update, installed version and protocol, how often it's asked for usage, the last failure if any, and every limit it reports.

## Keyboard shortcuts

| Shortcut                 | Action                        |
| ------------------------ | ----------------------------- |
| <kbd>⌘</kbd><kbd>O</kbd> | Open Quota                    |
| <kbd>⌘</kbd><kbd>N</kbd> | Add a quota                   |
| <kbd>⌘</kbd><kbd>R</kbd> | Refresh every integration now |
| <kbd>⌘</kbd><kbd>,</kbd> | Settings                      |
| <kbd>⌘</kbd><kbd>D</kbd> | Copy diagnostic dump          |
| <kbd>⌘</kbd><kbd>Q</kbd> | Quit Quota                    |
