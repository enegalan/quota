---
title: Create your first quota
description: Install an integration, connect it and turn one of its limits into a daily allowance.
sidebar:
  order: 2
---

A **quota** is one provider limit (for example Claude Code's weekly limit) that Quota plans day by day. Creating one takes four short steps.

## 1. Open the creation flow

Open the Quota window (menu bar › **Open**, or <kbd>⌘</kbd><kbd>O</kbd>), go to **Quotas** and click **Add Quota**, or press <kbd>⌘</kbd><kbd>N</kbd>.

## 2. Choose a provider

Pick the tool you use: Claude Code, OpenAI Codex CLI, GitHub Copilot, Cursor, JetBrains AI, Antigravity, Windsurf or Gemini CLI. Each row tells you where it stands: _Not installed_, _Installed_, _Connected_ or _Already has a quota_.

Quota skips the steps you don't need:

- **Install**: shown if the integration isn't installed yet. Quota installs it for you (_"Provider installed."_).
- **Connect**: shown if it isn't connected yet. Quota reads the sign-in of the tool you already use (_"Connected."_). There's nothing to type and no API key to paste.

:::tip
If connecting fails, sign in to the tool itself first (for example run `claude` or open Cursor and log in), then try again. See [Integrations](/quota/docs/integrations/overview/) for where each one looks.
:::

## 3. Pick the limit

Providers often meter several limits. If more than one can be planned, choose one in **Limit**. Each entry shows how many days are left in its window, for example _"Weekly — 5d left"_.

Only limits whose window lasts **at least a week** can become quotas. Shorter windows, such as Claude's 5-hour session or Windsurf's daily limit, still show in the menu bar as limits, but can't be planned. [Why?](/quota/docs/concepts/how-it-works/#limits-and-windows)

Want several? Create **one quota per limit**. Quota tells you how many of a provider's limits still have no quota.

## 4. Name it and choose a policy

- **Quota name**: pre-filled with the integration's name. Rename it whenever you like.
- **Policy**: how the remaining allowance is spread over the days. _Even_ is the default. You can change it later. See [Policies](/quota/docs/concepts/policies/).

Click **Create Quota**. Your daily allowance appears in the menu bar right away and updates on its own every time the provider reports new usage.

## Next steps

- Learn [how the allowance is calculated](/quota/docs/concepts/how-it-works/).
- Tune what the [menu bar](/quota/docs/guides/menu-bar/) shows.
- Turn on the [notifications](/quota/docs/guides/notifications/) you want.
