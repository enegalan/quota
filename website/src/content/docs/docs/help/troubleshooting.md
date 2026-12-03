---
title: Troubleshooting
description: What Quota's statuses and errors mean, and how to fix them.
sidebar:
  order: 1
---

## Integration statuses

| Status                                     | Meaning                                            | What to do                              |
| ------------------------------------------ | -------------------------------------------------- | --------------------------------------- |
| **Connected**                              | Signed in and reporting                            | Nothing                                 |
| **Syncing**                                | Asking for new usage right now                     | Wait                                    |
| **Sign in required**                       | No sign-in was found                               | Sign in to the tool, then **Reconnect** |
| **Session expired**                        | The tool's sign-in was rejected                    | Sign in again, then **Reconnect**       |
| **Update available**                       | A newer integration is bundled                     | **Update** (or **Update All**)          |
| **Install failed** / **Update failed**     | The integration couldn't be unpacked               | Try again, and report it if it persists |
| **Incompatible** / **Needs a newer Quota** | The integration speaks a protocol this app doesn't | Update Quota                            |

## Failure messages

| Message                                              | Meaning                                                                               | What to do                                            |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| _Authentication Required_ / _Authentication Expired_ | The provider rejected or couldn't find a sign-in                                      | Reconnect                                             |
| _Provider Unavailable_                               | The provider couldn't be reached (network down, timeout)                              | Quota retries automatically                           |
| _Rate Limited_                                       | The provider asked for less traffic                                                   | Wait. Consider a longer refresh interval              |
| _Usage Unavailable_                                  | The provider reported no usage                                                        | Check your plan includes that limit                   |
| _Invalid Response_ / _Plugin Error_                  | The provider's reply couldn't be read, often because an undocumented endpoint changed | [Report it](https://github.com/enegalan/quota/issues) |

When a refresh fails, Quota **keeps showing the last good reading** and says how old it is, e.g. _"Unable to update usage. Showing data from 2 hours ago."_

## The menu bar shows "—"

A dash means the value isn't known yet: no reading has arrived, or the limit is missing from the latest update. Press <kbd>⌘</kbd><kbd>R</kbd>, and check the integration's status in **Integrations**.

## "None of this provider's limits last long enough to plan as a quota"

Only limits with a window of at least a week can become quotas. See [Limits and windows](/quota/docs/concepts/how-it-works/#limits-and-windows).

## macOS keeps asking about Keychain access

Some integrations read the sign-in other apps store in your Keychain. Choose **Always Allow** so macOS doesn't ask on every refresh.

## Getting help

1. Choose **Quota › Copy Diagnostic Dump** (<kbd>⌘</kbd><kbd>D</kbd>). It copies a summary of your quotas, integrations, versions and recent failures. **Secrets are omitted**, but account labels (which may be email addresses) are included. Review it before sharing.
2. Integration logs are in `~/Library/Application Support/Quota/plugin-logs/`. They record which source a token came from, never the token itself.
3. [Open an issue](https://github.com/enegalan/quota/issues) with the dump and what you expected.
