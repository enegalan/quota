---
title: Privacy & security
description: What Quota reads, where it connects and what never leaves your Mac.
sidebar:
  order: 3
---

## The short version

- **No account, no backend, no cloud sync.** Quota has no servers.
- **No telemetry or analytics.**
- **Local data only**, in `~/Library/Application Support/Quota/`.
- **Credentials are only read.** Quota uses the sign-in of the tools you already have and never writes, refreshes or copies them into its own files, logs or diagnostic dump.

## Network connections

| Destination          | Why                                                                       |
| -------------------- | ------------------------------------------------------------------------- |
| `api.github.com`     | Quota's update check, about once a day (can be turned off). Copilot usage |
| `api.anthropic.com`  | Claude Code usage                                                         |
| `chatgpt.com`        | Codex usage                                                               |
| `cursor.com`         | Cursor usage                                                              |
| `antigravity.google` | Antigravity usage                                                         |

JetBrains AI, Windsurf and Gemini CLI make **no network requests**.

## How integrations run

Each integration is a separate small program that Quota starts for every reading. It gets a **minimal environment** (`PATH`, `HOME`, locale, temp folder and its own ID and version) and no arguments. It talks to Quota only through a JSON protocol on standard input and output. See [Plugin protocol](/quota/docs/developers/plugin-protocol/).

## Why Quota isn't sandboxed

To read the local sign-in and state files of other apps (Claude Code, Codex, Cursor, JetBrains IDEs, Windsurf…), Quota runs outside the macOS App Sandbox. That's also why it isn't on the Mac App Store.

## Signing

Releases are signed ad-hoc and **not notarised** yet, so macOS asks you to confirm the first launch. The source code is [open](https://github.com/enegalan/quota) under the MIT License, and each release ships SHA-256 checksums.
