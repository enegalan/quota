---
title: Writing an integration
description: Add support for a new AI provider to Quota, step by step.
sidebar:
  order: 3
---

Every provider is a small Swift package in `Integrations/<id>/`. The build discovers it automatically. There's no list to register it in.

## Layout

```
Integrations/acme/
├── Package.swift
├── logo.png                 # required, bundled with the app
├── Sources/
│   ├── main.swift           # the handler + serve()
│   ├── AcmeConstants.swift  # id, names, limits, endpoints
│   ├── TokenResolver.swift  # where credentials come from
│   ├── UsageClient.swift    # network or file reading
│   └── UsageNormaliser.swift# provider payload → UsageResult
└── Tests/AcmeProviderTests/
```

Rules:

- Product name `quota-provider-<id>`, a single executable target.
- Depend **only** on `PluginKit` and `ProviderSupport` from the root package.
- Follow the existing integrations' patterns for credentials, error mapping and logging.

## Package.swift

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "QuotaPluginAcme",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "quota-provider-acme", targets: ["QuotaPluginAcme"]),
    ],
    dependencies: [.package(path: "../../")],
    targets: [
        .executableTarget(
            name: "QuotaPluginAcme",
            dependencies: [
                .product(name: "PluginKit", package: "Quota"),
                .product(name: "ProviderSupport", package: "Quota"),
            ]
        ),
        .testTarget(
            name: "AcmeProviderTests",
            dependencies: ["QuotaPluginAcme", .product(name: "PluginKit", package: "Quota")]
        ),
    ]
)
```

## main.swift

Implement `ProviderPluginHandler` and hand it to `ProviderPlugin`. The serve loop, protocol and failure translation are done for you.

```swift
import Foundation
import PluginKit
import ProviderSupport

struct AcmeProvider: ProviderPluginHandler {
    private let log = ProviderLog(providerID: "acme")

    let descriptor = ProviderDescriptor(
        id: "acme",
        displayName: "Acme AI",
        description: "Monthly credits from Acme AI.",
        capabilities: [.automaticUsageRetrieval, .automaticPeriodDetection],
        suggestedRefreshIntervalSeconds: 300,
        limits: [ProviderLimit(id: "monthly", name: "Monthly", menuBarLabel: "1m")]
    )

    func connect(_ request: ConnectRequest) throws -> ConnectResult {
        let token = try TokenResolver.resolve()        // throw notAuthenticated if none
        log.note("token source=\(token.source.rawValue)") // never log the token
        return ConnectResult(accountLabel: token.email)
    }

    func fetchUsage(_ request: FetchUsageRequest) throws -> UsageResult {
        let token = try TokenResolver.resolve()
        let usage = try UsageClient.fetch(token: token, localDate: request.localDate)
        guard !usage.quotas.isEmpty else { throw ProviderError(code: .nothingToReport) }
        return usage
    }
}

ProviderPlugin(handler: AcmeProvider()).serve()
```

`disconnect()` has a default that drops nothing, which is right when credentials belong to another app.

## Helpers in ProviderSupport

| Helper                                                 | Use it for                                                                    |
| ------------------------------------------------------ | ----------------------------------------------------------------------------- |
| `CredentialResolver`                                   | Try sources in order: state database, Keychain, credentials file, desktop app |
| `KeychainReader`, `CredentialsFileReader`              | Read another tool's stored sign-in                                            |
| `VSCodeStateDatabase`, `ElectronSafeStorage`           | Read and decrypt Electron/VS Code-based editors' state                        |
| `JWT`                                                  | Inspect token type, expiry and email                                          |
| `HTTPClient` (`getJSON`, `postJSON`), `HTTPFixture`    | Requests with sane timeouts, and fixtures for tests                           |
| `ProviderLog`                                          | Prefixed stderr logging                                                       |
| `UsagePeriod`, `DayFormat`, `Percentage`, `JSONAccess` | Normalising payloads                                                          |

## Guidelines

- **Read, never write** another tool's credentials. Return an account label, never a secret.
- Only limits with a window of **at least a week** can become quotas. Shorter ones still show in the menu bar.
- Map failures to the right [error code](/quota/docs/developers/plugin-protocol/#error-codes). HTTP 401/403 → `authenticationFailed`, 429 → `rateLimited`.
- Remember the plugin gets a [minimal environment](/quota/docs/developers/plugin-protocol/#environment). Don't rely on shell variables.
- Write tests against recorded fixtures. Tests run with the network blocked.

## Try it

```sh
make integrations integration-tests
make run
```

Your integration appears in **Integrations › Available**. Add it to `PROVIDERS.md` and open a pull request.
