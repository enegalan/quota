---
title: OpenAI Codex CLI
description: How Quota reads your ChatGPT plan's Codex limits from the Codex CLI sign-in.
sidebar:
  order: 2
---

The Codex limits of your ChatGPT plan, read from the **Codex CLI** sign-in.

## Limits

| Limit          | Menu bar | Plannable |
| -------------- | -------- | --------- |
| 5-hour session | `5h`     | No        |
| Weekly         | `1w`     | Yes       |

Any extra rate limits your plan reports are shown too.

## Sign-in sources

Quota looks in `$CODEX_HOME` (default `~/.codex`) and follows the `cli_auth_credentials_store` setting in `config.toml`:

| Setting          | Where Quota reads                         |
| ---------------- | ----------------------------------------- |
| `file` (default) | `auth.json`                               |
| `keyring`        | Keychain item **Codex Auth**              |
| `auto`           | Keychain first, then `auth.json`          |
| `ephemeral`      | Nothing is stored, so Quota can't connect |

## Network

`GET https://chatgpt.com/backend-api/wham/usage`. This is an undocumented endpoint.

## Troubleshooting

- **Sign in required**: run `codex login`, then **Reconnect**.
- With `ephemeral` credentials there's nothing for Quota to read. Switch to `file` or `keyring`.
