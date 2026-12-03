import Foundation
import PluginKit
import ProviderSupport

/// Turning a Gemini usage payload into `UsageResult`.
enum UsageNormaliser {
    static func usageResult(
        from json: [String: Any],
        updatedAtDay: String
    ) throws -> UsageResult {
        var quotas: [ProviderUsage] = []

        if let usage = monthlyBucket(from: json, updatedAtDay: updatedAtDay) {
            quotas.append(usage)
        }

        guard !quotas.isEmpty else {
            throw UsageDataError.noUsableMeter
        }
        return UsageResult(quotas: quotas, supportsHistorical: false)
    }

    private static func monthlyBucket(
        from json: [String: Any],
        updatedAtDay: String
    ) -> ProviderUsage? {
        let payload = (json[GeminiConstants.monthlyBucketID] as? [String: Any]) ?? json
        guard let utilization = JSONAccess.double(payload, key: "utilization"),
              let start = JSONAccess.string(payload, key: "period_start"),
              let end = JSONAccess.string(payload, key: "period_end")
        else { return nil }

        return ProviderUsage(
            externalID: GeminiConstants.monthlyBucketID,
            displayName: GeminiConstants.monthlyDisplayName,
            bucketID: GeminiConstants.monthlyBucketID,
            bucketDisplayName: GeminiConstants.monthlyDisplayName,
            usagePercentage: Percentage.clamp(utilization),
            periodStart: start,
            periodEnd: end,
            updatedAt: updatedAtDay
        )
    }
}
