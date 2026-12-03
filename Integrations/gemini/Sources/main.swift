import Foundation
import PluginKit
import ProviderSupport

//  Gemini CLI provider plugin.
//
//  Everything Gemini's own lives in this file: what it is, where its
//  credentials are, and how its payloads become readings. The loop, the HTTP,
//  the credential walk and the failure translation are `ProviderSupport`'s.

struct GeminiProvider: ProviderPluginHandler {
    private let log = ProviderLog(providerID: GeminiConstants.providerID)

    let descriptor = ProviderDescriptor(
        id: GeminiConstants.providerID,
        displayName: GeminiConstants.displayName,
        description: GeminiConstants.description,
        capabilities: [.automaticUsageRetrieval, .automaticPeriodDetection],
        suggestedRefreshIntervalSeconds: GeminiConstants.suggestedRefreshIntervalSeconds,
        limits: GeminiConstants.limits
    )

    func connect(_ request: ConnectRequest) throws -> ConnectResult {
        let resolved = try TokenResolver.resolve()
        log.note("token source=\(resolved.source.rawValue)")
        return ConnectResult(accountLabel: TokenResolver.accountLabel(for: resolved.value))
    }

    func fetchUsage(_ request: FetchUsageRequest) throws -> UsageResult {
        let resolved = try TokenResolver.resolve()
        let usage = try UsageClient.fetchUsage(
            credential: resolved.value,
            localDate: request.localDate
        )
        guard !usage.quotas.isEmpty else {
            throw ProviderError(code: .nothingToReport)
        }
        return usage
    }
}

ProviderPlugin(handler: GeminiProvider()).serve()
