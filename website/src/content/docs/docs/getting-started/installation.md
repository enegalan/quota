---
title: Install Quota
description: Download Quota, open it for the first time and get past the Gatekeeper prompt.
sidebar:
  order: 1
---

## Requirements

- macOS 14 Sonoma or later
- A Mac with Apple Silicon or an Intel processor

## Download

Every version is published on [GitHub Releases](https://github.com/enegalan/quota/releases/latest). Each release has two downloads:

| File                         | For                          |
| ---------------------------- | ---------------------------- |
| `Quota-<version>-arm64.zip`  | Apple Silicon (M1 and later) |
| `Quota-<version>-x86_64.zip` | Intel Macs                   |

Each zip comes with a `.sha256` file if you want to verify the download:

```sh
shasum -a 256 Quota-1.5.0-arm64.zip
```

Unzip it, move **Quota.app** to your **Applications** folder and open it.

## First launch and Gatekeeper

Quota is signed ad-hoc and is **not notarised by Apple** yet, so macOS asks for confirmation the first time you open it.

1. Open Quota. If macOS blocks it, dismiss the dialog.
2. Go to **System Settings › Privacy & Security**.
3. Scroll down and click **Open Anyway** next to Quota, then confirm.

You only need to do this once per version.

:::note
Some integrations read credentials that other apps keep in your Keychain (for example Claude Code's or Cursor's). macOS may ask whether Quota can access them. Allow it if you want that integration to work.
:::

## What you'll see

On first run Quota has nothing installed. The window greets you with **Welcome to Quota** and a **Browse Integrations** button, and the menu bar popover says _"Connect an integration to start tracking usage."_

Next: [create your first quota](/quota/docs/getting-started/first-quota/).

## Updating

Quota checks GitHub for a new release about once a day (you can turn this off in [Settings](/quota/docs/guides/settings/#updates)). When there is one, it opens the release page in your browser. **It does not download or install anything by itself.** Download the new zip and replace the app in Applications.

## Uninstalling

Quit Quota (menu bar › **Quit**), then delete **Quota.app**. Your quotas and history live in `~/Library/Application Support/Quota/`. Delete that folder too if you want to remove everything. See [Data and files](/quota/docs/help/data-and-files/).
