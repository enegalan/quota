import Foundation
import PluginKit
import ProviderSupport

/// Turning Windsurf's cached plan payload into `UsageResult`.
enum UsageNormaliser {
    static func usageResult(
        from json: [String: Any],
        updatedAtDay: String
    ) throws -> UsageResult {
        var quotas: [ProviderUsage] = []

        if let daily = dailyBucket(from: json, updatedAtDay: updatedAtDay) {
            quotas.append(daily)
        }
        if let weekly = weeklyBucket(from: json, updatedAtDay: updatedAtDay) {
            quotas.append(weekly)
        }
        if quotas.isEmpty, let prompt = promptBucket(from: json, updatedAtDay: updatedAtDay) {
            quotas.append(prompt)
        }

        guard !quotas.isEmpty else {
            throw UsageDataError.noUsableMeter
        }
        return UsageResult(quotas: quotas, supportsHistorical: false)
    }

    private static func dailyBucket(
        from json: [String: Any],
        updatedAtDay: String
    ) -> ProviderUsage? {
        guard let utilization = utilization(
            from: json,
            remainingKeys: ["dailyQuotaRemainingPercent", "daily_quota_remaining_percent"],
            directKeys: ["dailyPercent", "daily"]
        ) else { return nil }

        let reset = resetInstant(
            in: json,
            keys: ["dailyResetAt", "daily_reset_at", "dailyReset", "daily_reset"]
        )
        let window = rollingWindow(endingAt: reset, duration: WindsurfConstants.dayWindow, now: Date())
        return makeUsage(
            bucketID: WindsurfConstants.dailyBucketID,
            displayName: WindsurfConstants.dailyDisplayName,
            utilization: utilization,
            window: window,
            updatedAtDay: updatedAtDay
        )
    }

    private static func weeklyBucket(
        from json: [String: Any],
        updatedAtDay: String
    ) -> ProviderUsage? {
        guard let utilization = utilization(
            from: json,
            remainingKeys: ["weeklyQuotaRemainingPercent", "weekly_quota_remaining_percent"],
            directKeys: ["weeklyPercent", "weekly"]
        ) else { return nil }

        let reset = resetInstant(
            in: json,
            keys: ["weeklyResetAt", "weekly_reset_at", "weeklyReset", "weekly_reset"]
        )
        let window = rollingWindow(endingAt: reset, duration: WindsurfConstants.weekWindow, now: Date())
        return makeUsage(
            bucketID: WindsurfConstants.weeklyBucketID,
            displayName: WindsurfConstants.weeklyDisplayName,
            utilization: utilization,
            window: window,
            updatedAtDay: updatedAtDay
        )
    }

    private static func promptBucket(
        from json: [String: Any],
        updatedAtDay: String
    ) -> ProviderUsage? {
        guard let usage = json["usage"] as? [String: Any],
              let used = JSONAccess.double(usage, key: "usedMessages"),
              let total = JSONAccess.double(usage, key: "messages"),
              total > 0,
              let share = Percentage.of(used: used, limit: total)
        else { return nil }

        let window = billingWindow(in: json)
        return makeUsage(
            bucketID: WindsurfConstants.promptBucketID,
            displayName: WindsurfConstants.promptDisplayName,
            utilization: share,
            window: window,
            updatedAtDay: updatedAtDay
        )
    }

    private static func utilization(
        from json: [String: Any],
        remainingKeys: [String],
        directKeys: [String]
    ) -> Double? {
        for key in remainingKeys {
            if let remaining = JSONAccess.double(json, key: key) {
                return Percentage.clamp(100.0 - remaining)
            }
        }
        if let quotaUsage = json["quotaUsage"] as? [String: Any] {
            for key in directKeys {
                if let used = JSONAccess.double(quotaUsage, key: key) {
                    return Percentage.clamp(used)
                }
            }
        }
        for key in directKeys {
            if let used = JSONAccess.double(json, key: key) {
                return Percentage.clamp(used)
            }
        }
        return nil
    }

    private static func resetInstant(in json: [String: Any], keys: [String]) -> Date? {
        for key in keys {
            if let seconds = JSONAccess.double(json, key: key) {
                return Date(timeIntervalSince1970: seconds)
            }
            if let text = JSONAccess.string(json, key: key) {
                return DayFormat.instant(fromISO8601: text)
            }
        }
        return nil
    }

    private static func rollingWindow(
        endingAt reset: Date?,
        duration: TimeInterval,
        now: Date
    ) -> (start: String, end: String) {
        let end = reset ?? now
        let start = end.addingTimeInterval(-duration)
        return (
            DayFormat.instantString(from: start),
            DayFormat.instantString(from: end)
        )
    }

    private static func billingWindow(in json: [String: Any]) -> (start: String, end: String) {
        let start = JSONAccess.string(json, key: "planStart")
            ?? JSONAccess.string(json, key: "plan_start")
        let end = JSONAccess.string(json, key: "planEnd")
            ?? JSONAccess.string(json, key: "plan_end")
        if let start, let end {
            return (start, end)
        }
        let interval = Calendar.current.dateInterval(of: .month, for: Date()) ?? DateInterval(
            start: Date(),
            duration: 30 * 24 * 60 * 60
        )
        return (
            DayFormat.instantString(from: interval.start),
            DayFormat.instantString(from: interval.end)
        )
    }

    private static func makeUsage(
        bucketID: String,
        displayName: String,
        utilization: Double,
        window: (start: String, end: String),
        updatedAtDay: String
    ) -> ProviderUsage {
        ProviderUsage(
            externalID: bucketID,
            displayName: displayName,
            bucketID: bucketID,
            bucketDisplayName: displayName,
            usagePercentage: Percentage.clamp(utilization),
            periodStart: window.start,
            periodEnd: window.end,
            updatedAt: updatedAtDay
        )
    }
}
