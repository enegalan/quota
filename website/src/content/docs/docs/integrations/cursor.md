---
title: Cursor
description: How Quota reads your Cursor plan usage from the Cursor app's session.
sidebar:
  order: 4
---

:::caution[Unofficial]
Cursor has no public usage API. Quota uses the session of the Cursor app and the same dashboard endpoints the website uses.
:::

## Limits

| Limit           | Plannable |
| --------------- | --------- |
| Included Models | Yes       |
| Other Models    | Yes       |

The window follows your billing cycle.

## Sign-in sources, in order

1. Cursor's own state database: `~/Library/Application Support/Cursor/User/globalStorage/state.vscdb`, decrypted with the **Cursor Safe Storage** Keychain key
2. Keychain items used by Cursor (**cursor-access-token**, **Cursor Auth**)
3. `~/.cursor/auth.json`, `~/.config/cursor/auth.json` or `~/Library/Application Support/Cursor/User/credentials.json`

The session must still be valid. The account label is the email Cursor cached.

## Network

`POST https://cursor.com/api/dashboard/get-current-period-usage`, falling back to `GET https://cursor.com/api/usage-summary`.

## Troubleshooting

- **Session expired**: open Cursor, sign in again, then **Reconnect**.
