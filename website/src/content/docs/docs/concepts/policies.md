---
title: Allocation policies
description: Even, Weekly and Custom. How Quota spreads your remaining allowance over the days.
sidebar:
  order: 2
---

A policy decides **what share of the remaining allowance each day gets**. Every quota has one, and you can change it at any time from the quota's **Policy** section (**Save Policy**).

Whatever you choose, only days from **today to the end of the window** count, and the shares always add up to everything that remains.

## Even

> The same share on every day.

`remaining ÷ days left`. This is the default, and the right choice if you work about the same amount every day.

## Weekly

> Weighted by weekday.

Each weekday has a **weight** from 0 to 10. A day's share is its weight divided by the total weight of the days left.

Presets:

| Preset             | What it does                        |
| ------------------ | ----------------------------------- |
| **Equal week**     | Gives every weekday the same share  |
| **Workdays only**  | Weight 1 on weekdays, 0 at weekends |
| **Boost weekends** | Adds one weight to each weekend day |

Days weighted zero get no allowance. At least one day must keep a weight above zero. Bars in the editor show each weekday's share of the week.

## Custom

> Assigned by hand.

Pick days on a calendar and give each a percentage of the allowance. The editor shows how much is **Assigned** and what's still to assign. **Even** fills every day with an equal share in one click, and **Clear** starts over.

How Quota treats a custom plan:

- **Exactly 100% assigned**: _"Every percent of the allowance has a day."_
- **Less than 100%**: the rest is spread evenly over the days you left empty. If every day already has a share, the rest is added in proportion to them.
- **More than 100%**: every day is scaled down to fit. _"Overallocated by … The days have been trimmed to fit."_

Only days still inside the window count. Shares you gave to past days are ignored.

## When no day is eligible

If a policy leaves no eligible day (for example _Workdays only_ on a Saturday when the window ends on Sunday), Quota keeps the allowance and doesn't throw it away:

> Eligible days: 0. … of your quota is unallocated. Your quota has not been discarded. Extend the period or change the policy to spend it.
