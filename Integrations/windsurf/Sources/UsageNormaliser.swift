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
        // Each meter stands alone: a daily bucket without a reset does not make
        // the weekly one unreadable. A meter that failed is left out; when every
        // meter failed, the first failure is what is reported.
        var firstFailure: Error?
        for build in [dailyBucket, weeklyBucket] {
            do {
                if let usage = try build(json, updatedAtDay) {
                    quotas.append(usage)
                }
            } catch {
                firstFailure = firstFailure ?? error
            }
        }
        if quotas.isEmpty, let firstFailure {
            throw firstFailure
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
    ) throws -> ProviderUsage? {
        guard let utilization = utilization(
            from: json,
            remainingKeys: ["dailyQuotaRemainingPercent", "daily_quota_remaining_percent"],
            directKeys: ["dailyPercent", "daily"]
        ) else { return nil }

        let reset = resetInstant(
            in: json,
            keys: ["dailyResetAt", "daily_reset_at", "dailyReset", "daily_reset"]
        )
        let window = try rollingWindow(endingAt: reset, duration: WindsurfConstants.dayWindow, resetKey: "dailyResetAt")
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
    ) throws -> ProviderUsage? {
        guard let utilization = utilization(
            from: json,
            remainingKeys: ["weeklyQuotaRemainingPercent", "weekly_quota_remaining_percent"],
            directKeys: ["weeklyPercent", "weekly"]
        ) else { return nil }

        let reset = resetInstant(
            in: json,
            keys: ["weeklyResetAt", "weekly_reset_at", "weeklyReset", "weekly_reset"]
        )
        let window = try rollingWindow(
            endingAt: reset,
            duration: WindsurfConstants.weekWindow,
            resetKey: "weeklyResetAt"
        )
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

    /// The window ending at the meter's reset.
    ///
    /// A missing or unparseable reset is a failure rather than a window ending
    /// now: a period whose end is the reading's own instant has already ended,
    /// and the host would refuse it as a cycle that is over.
    private static func rollingWindow(
        endingAt reset: Date?,
        duration: TimeInterval,
        resetKey: String
    ) throws -> (start: String, end: String) {
        guard let end = reset else {
            throw UsageDataError.missingField(resetKey)
        }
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
