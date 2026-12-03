---
title: How Quota works
description: Quotas, limits, windows, renewal and how today's allowance is calculated.
sidebar:
  order: 1
---

Quota answers one question: **how much of my remaining quota can I use today, without running out before it renews?** It doesn't just show how much you've used. It turns what's left into a plan.

## Limits and windows

Providers meter usage in **limits**. Examples are Claude Code's _5-hour session_, _Weekly_, _Weekly Opus_ and _Weekly Sonnet_, or Copilot's _Premium requests_. Every limit has:

- a **usage percentage**, from 0% to 100%
- a **window**: the period it covers, from its start to the moment it resets

Quota reads both from the provider. You never enter dates or numbers by hand.

A limit can be **planned** (turned into a quota) only if its window lasts **at least one week**. A 5-hour or 1-day window is too short to spread over days, so those limits are shown in the menu bar for reference only.

## Quotas

A **quota** watches one limit of one provider and plans it. You can have several quotas, but only **one per provider and limit**.

A quota has a name, the limit it watches, and a [policy](/quota/docs/concepts/policies/). Its period is always the limit's current window.

## Today's allowance

Every time a provider reports new usage, Quota rebuilds the plan:

1. **Remaining**: `100% − usage%` of the limit.
2. **Days left**: every day from today to the day the window ends, today included.
3. **Policy**: decides each day's share of the remaining allowance.

For example, with 62% of a weekly limit left, five days to go (Wednesday to Sunday) and the _Workdays only_ policy, only Wednesday, Thursday and Friday get a share:

```
62% ÷ 3 days = 20.7% today
```

Shares are rounded to hundredths in a way that keeps their total exactly equal to what's left.

For today, Quota shows three figures:

| Figure        | Meaning                                                                   |
| ------------- | ------------------------------------------------------------------------- |
| **Planned**   | Today's share in the current plan                                         |
| **Used**      | How much of the limit you've used today, from the readings Quota has seen |
| **Remaining** | Planned minus used, never below zero                                      |

### Unused allowance carries forward

Since the plan always spreads _what remains_ over _the days that remain_, anything you don't use today is spread over the following days. Using more than planned lowers the shares of the days after. You don't need to correct anything by hand.

## Renewal

When a limit resets, the provider reports a new window. Quota notices, closes the old cycle (its completed days stay in [usage history](/quota/docs/guides/quota-window/#usage-history)) and starts planning the new window automatically.

If a provider stops reporting the limit a quota watches, the quota keeps its last data and shows _"The provider is no longer reporting …"_. You can then choose another limit to watch with **Watch instead**.

## When readings happen

Quota asks each integration for fresh usage on a schedule: every 5 minutes by default, adjustable from 1 minute to 1 hour in [Settings](/quota/docs/guides/settings/#refresh). It also asks when you open the popover, when you press **Refresh** (<kbd>⌘</kbd><kbd>R</kbd>), and when your network comes back. After failures it waits longer between attempts, and background refresh pauses in Low Power Mode.

Readings older than 30 minutes are considered ageing, and older than an hour stale. Quota tells you when it's showing older data.
