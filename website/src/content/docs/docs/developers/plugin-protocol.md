---
title: Plugin protocol
description: The NDJSON contract between Quota and provider integrations.
sidebar:
  order: 4
---

Integrations are executables that Quota starts with **no arguments** and a minimal environment. They speak **newline-delimited JSON** on stdin/stdout: one request per line, one response per line, each line at most 1 MiB. Dates are ISO 8601. Anything written to stderr goes to the integration's log.

The Swift types live in `Sources/PluginKit`. If you use `ProviderSupport` you never touch the wire directly.

## Environment

Only these variables are passed: `PATH`, `HOME`, `LANG`, `LC_ALL`, `TMPDIR`, `QUOTA_PROVIDER_ID`, `QUOTA_PROVIDER_VERSION`, `QUOTA_PROTOCOL_MIN`, `QUOTA_PROTOCOL_MAX`.

## Lifecycle

For every reading Quota runs: launch → `describe` → `connect` → `fetchUsage` → shut down.

- Each call must answer within **10 seconds**, or the process is killed.
- The `id` in `describe` must match the ID the integration was launched as.
- Protocol versions: the integration declares a range, which must sit inside the host's range (`1.0.0`…`1.9.0`).

## Messages

Request:

```json
{
  "id": "req-1",
  "method": "fetchUsage",
  "payload": { "kind": "fetchUsage", "value": { "localDate": "2026-12-03" } }
}
```

Methods: `describe`, `connect` (`{"credentials": null}`), `disconnect` (`{}`), `fetchUsage` (`{"localDate":"yyyy-MM-dd"}`).

Response:

```json
{"id":"req-1","result":{"kind":"success","value":{ … }}}
{"id":"req-1","result":{"kind":"failure","value":{"code":3,"message":"Not signed in"}}}
```

### describe → ProviderDescriptor

| Field                              |                                                                                                                                                   |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`, `displayName`, `description` | Identity                                                                                                                                          |
| `capabilities`                     | Bitmask: automaticUsageRetrieval 1, automaticPeriodDetection 2, multipleQuotas 4, historicalUsage 8, backgroundRefresh 16, localAuthentication 32 |
| `protocolRange`                    | `{ "minimum": "1.0.0", "maximum": "1.0.0" }`                                                                                                      |
| `suggestedRefreshIntervalSeconds`  | Optional. Every bundled integration uses 300                                                                                                      |
| `limits`                           | `[{ id, name, menuBarLabel, shownWhenUnavailable }]`                                                                                              |

### connect → ConnectResult

`{ "accountLabel": "you@example.com" }`. A missing or empty label means _not authenticated_. Return a label, **never the credential**.

### fetchUsage → UsageResult

```json
{
  "quotas": [
    {
      "externalID": "weekly",
      "displayName": "Weekly",
      "bucketID": "weekly",
      "bucketDisplayName": "Weekly",
      "usagePercentage": 38.0,
      "periodStart": "2026-12-01T09:00:00Z",
      "periodEnd": "2026-12-08T09:00:00Z",
      "updatedAt": "2026-12-03T10:41:00Z"
    }
  ],
  "supportsHistorical": false
}
```

- `usagePercentage` must be between 0 and 100.
- `bucketID` must be non-empty, without whitespace and unique.
- Periods are `yyyy-MM-dd` or an ISO 8601 instant.
- Reporting no buckets is an error. Fail with `nothingToReport` instead.

## Error codes

| Code | Name                 | Shown as                                      |
| ---- | -------------------- | --------------------------------------------- |
| 1    | notInstalled         | This provider is not installed.               |
| 2    | notPermitted         | The app is not allowed to read this provider. |
| 3    | notAuthenticated     | Sign in to this provider to see its usage.    |
| 4    | authenticationFailed | This provider rejected the sign-in.           |
| 5    | networkUnavailable   | This provider could not be reached.           |
| 6    | invalidResponse      | This provider sent something unreadable.      |
| 7    | nothingToReport      | This provider reported no usage.              |
| 8    | pluginError          | This provider's plugin stopped working.       |
| 9    | providerError        | This provider reported a problem.             |
| 10   | rateLimited          | This provider asked for less traffic.         |
