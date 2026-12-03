---
title: GitHub Copilot
description: How Quota reads your Copilot premium requests, chat and completion limits.
sidebar:
  order: 3
---

Premium requests, chat and completions from your **GitHub Copilot** plan, including Free and limited plans.

## Limits

| Limit            | Plannable |
| ---------------- | --------- |
| Premium requests | Yes       |
| Chat             | Yes       |
| Completions      | Yes       |

Unlimited limits on your plan are skipped. The window runs up to your plan's reset date (or the calendar month).

## Sign-in sources, in order

1. The Keychain item **copilot-cli**, created by the Copilot CLI
2. `~/.copilot/config.json`
3. The GitHub CLI: `gh auth token`

The account label comes from the GitHub CLI's `~/.config/gh/hosts.yml`, or from your GitHub profile.

## Network

`GET https://api.github.com/copilot_internal/user`. This is an undocumented endpoint.

## Troubleshooting

- **Sign in required**: sign in with the Copilot CLI, or run `gh auth login`, then **Reconnect**.
