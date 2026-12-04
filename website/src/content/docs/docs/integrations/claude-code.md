---
title: Claude Code
description: How Quota reads your Claude subscription usage via Claude Code or the Claude desktop app.
sidebar:
  order: 1
---

The usage your Claude subscription reports, via **Claude Code** or the **Claude desktop app**. You only need to be signed in to one of them.

## Limits

| Limit          | Menu bar | Plannable                                   |
| -------------- | -------- | ------------------------------------------- |
| 5-hour session | `5h`     | No (window shorter than a week)             |
| Weekly         | `1w`     | Yes                                         |
| Weekly Opus    |          | Yes                                         |
| Weekly Sonnet  |          | Yes                                         |
| Extra usage    |          | Yes (credits used this calendar month, UTC) |

Model-specific weekly limits your plan reports also appear as _Weekly <model>_.

## Sign-in sources, in order

1. `~/.claude/.credentials.json`
2. The Keychain item **Claude Code-credentials**, created by Claude Code
3. The Claude desktop app's sign-in (`~/Library/Application Support/Claude/config.json`, decrypted with its **Claude Safe Storage** Keychain key)

The account label comes from `~/.claude.json`, or from your subscription type.

## Network

`GET https://api.anthropic.com/api/oauth/usage`. This is an undocumented endpoint.

## Troubleshooting

- **Sign in required**: run `claude` and log in, or sign in to the Claude desktop app, then **Reconnect**.
- macOS asks to allow Keychain access: allow it so Quota can read the sign-in.
