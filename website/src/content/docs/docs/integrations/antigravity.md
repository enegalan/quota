---
title: Antigravity
description: How Quota reads Antigravity AI credits and plan usage.
sidebar:
  order: 6
---

AI credits and plan usage from **Antigravity** by Google.

## Limits

| Limit      | Plannable |
| ---------- | --------- |
| AI credits | Yes       |
| Plan usage | Yes       |

## Sign-in sources, in order

1. `~/.config/antigravity/auth.json`
2. `~/.antigravity/auth.json`
3. `~/Library/Application Support/Antigravity/auth.json`

The account label is the email in the sign-in token.

## Network

`GET https://antigravity.google/api/usage`. This endpoint was discovered rather than documented, and may change.

## Troubleshooting

- **Sign in required**: sign in to Antigravity, then **Reconnect**.
