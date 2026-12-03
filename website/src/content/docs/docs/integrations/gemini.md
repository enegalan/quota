---
title: Gemini CLI
description: "Gemini CLI support in Quota is experimental: what works and what doesn't yet."
sidebar:
  order: 8
---

:::danger[Experimental]
Gemini CLI doesn't expose a live usage meter yet. Quota can connect to your Gemini CLI sign-in, but it **only shows usage when a local usage snapshot is present**. Otherwise it reports _"This provider reported no usage."_
:::

## Limits

| Limit   | Menu bar | Plannable |
| ------- | -------- | --------- |
| Monthly | `1m`     | Yes       |

## Sign-in sources, in order

1. `~/.gemini/oauth_creds.json`
2. `~/.gemini/gemini-credentials.json`

The sign-in must include your email.

## Usage

Read from `~/.gemini/quota_usage_snapshot.json` if it exists. No network request is made.

This integration will report live usage once a reliable meter is available.
