---
title: Notifications
description: The three alerts Quota can send, when they fire and how to silence them.
sidebar:
  order: 3
---

Quota aims for low noise: three kinds of alert, each with its own switch in [Settings › Notifications](/quota/docs/guides/settings/#notifications).

## Limit reached

_On by default._ Fires when a fresh reading shows a limit at 100%.

> **Claude Code · Weekly**
> The allowance for Weekly is used up. It resets on 2026-12-08.

## Sign-in required

_On by default._ Fires when an integration can no longer sign in, for example because your session in that tool expired.

> **Cursor**
> Cursor needs to be signed in again. The figures shown are from 2 hours ago.

Sign in to the tool again, then use **Reconnect** in Integrations.

## Today's share nearly spent

_Off by default._ Fires when what's left of today's planned share drops below your threshold (default 10%, adjustable from 1% to 50%).

> 2.07% of today's 20.70% is left.

## How alerts behave

- An alert fires **once per condition**. It won't repeat while the condition holds, and can fire again after it clears (for example after the limit resets).
- Usage alerts are never sent from stale readings (older than 30 minutes) or missing ones.
- There are no quiet hours. Use **macOS Focus** or **Do Not Disturb** to silence Quota.

## Notification Centre unavailable?

Quota asks for permission when notifications are enabled. If you declined, or if macOS refuses to register this build (Quota isn't signed with a Developer ID yet), Settings shows:

> Notification Centre is unavailable for this build. Alerts still show in the popover.

To grant permission later, go to **System Settings › Notifications › Quota**.
