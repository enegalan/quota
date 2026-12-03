import Foundation
import PluginKit
import ProviderSupport

//  Windsurf provider plugin.
//
//  Everything Windsurf's own lives in this file: what it is, where its
//  credentials are, and how its payloads become readings. The loop, the HTTP,
//  the credential walk and the failure translation are `ProviderSupport`'s.

struct WindsurfProvider: ProviderPluginHandler {
    private let log = ProviderLog(providerID: WindsurfConstants.providerID)

    let descriptor = ProviderDescriptor(
        id: WindsurfConstants.providerID,
        displayName: WindsurfConstants.displayName,
        description: WindsurfConstants.description,
        capabilities: [.automaticUsageRetrieval, .multipleQuotas, .automaticPeriodDetection],
        suggestedRefreshIntervalSeconds: WindsurfConstants.suggestedRefreshIntervalSeconds,
        limits: WindsurfConstants.limits
    )

    func connect(_ request: ConnectRequest) throws -> ConnectResult {
        let resolved = try TokenResolver.resolve()
        log.note("token source=\(resolved.source.rawValue)")
        return ConnectResult(accountLabel: TokenResolver.accountLabel(for: resolved.value))
    }

    func fetchUsage(_ request: FetchUsageRequest) throws -> UsageResult {
        _ = try TokenResolver.resolve()
        let usage = try UsageClient.fetchUsage(localDate: request.localDate)
        guard !usage.quotas.isEmpty else {
            throw ProviderError(code: .nothingToReport)
        }
        return usage
    }
}

ProviderPlugin(handler: WindsurfProvider()).serve()
