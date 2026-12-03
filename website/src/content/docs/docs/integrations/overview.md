---
title: Integrations overview
description: Which AI tools Quota supports, what each one reports and how Quota signs in.
sidebar:
  order: 0
  label: Overview
---

Each provider is a small, separate **integration** that you install, connect, update or remove from **Integrations** in the Quota window. Integrations reuse the sign-in of the tool you already use. Quota never asks for a password or API key, and only **reads** those credentials. It never writes or refreshes them.

| Integration                                          | Status       | Limits                                                          | Network            |
| ---------------------------------------------------- | ------------ | --------------------------------------------------------------- | ------------------ |
| [Claude Code](/quota/docs/integrations/claude-code/) | Supported    | 5-hour session, Weekly, Weekly Opus, Weekly Sonnet, Extra usage | api.anthropic.com  |
| [OpenAI Codex CLI](/quota/docs/integrations/codex/)  | Supported    | 5-hour session, Weekly                                          | chatgpt.com        |
| [GitHub Copilot](/quota/docs/integrations/copilot/)  | Supported    | Premium requests, Chat, Completions                             | api.github.com     |
| [Cursor](/quota/docs/integrations/cursor/)           | Unofficial   | Included Models, Other Models                                   | cursor.com         |
| [JetBrains AI](/quota/docs/integrations/jetbrains/)  | Supported    | Monthly credits, Top-up credits                                 | None (fully local) |
| [Antigravity](/quota/docs/integrations/antigravity/) | Supported    | AI credits, Plan usage                                          | antigravity.google |
| [Windsurf](/quota/docs/integrations/windsurf/)       | Unofficial   | Daily, Weekly, Prompt credits                                   | None (fully local) |
| [Gemini CLI](/quota/docs/integrations/gemini/)       | Experimental | Monthly                                                         | None               |

:::caution[Undocumented sources]
Most providers don't publish a usage API. Quota reads the same endpoints or local files their own apps use. These can change without notice, and an integration may stop working until it's updated. _Unofficial_ marks integrations that rely entirely on an editor's private state, and _Experimental_ marks one with no live usage source yet.
:::

## Common behaviour

- Every integration suggests a refresh every **5 minutes**. You can change it per integration in [Settings](/quota/docs/guides/settings/#refresh).
- Credential sources are tried **in the order listed** on each page, and the first one that works is used.
- Requests time out after 8 seconds. A rejected sign-in shows as _Sign in required_ or _Session expired_, and too many requests as _Rate Limited_.
- Reading another app's Keychain item may make macOS ask for permission the first time.

## On the roadmap

Planned: GitHub Copilot CLI, Amazon Q Developer. Candidates: Sourcegraph Cody, Supermaven, CodeGPT. Being researched: Zed AI, Xcode Intelligence, Visual Studio Copilot, Replit Agent, Project IDX, Devin.

Want to add one? See [Writing an integration](/quota/docs/developers/writing-an-integration/).
