import Foundation
import PluginKit
import ProviderSupport

/// Why Windsurf's local state could not be used as a sign-in.
enum WindsurfCredentialError: Error, Equatable, ProviderFailure {
    case missingSession

    var providerError: ProviderError {
        ProviderError(code: .authenticationFailed)
    }
}

/// A Windsurf session marker: enough to know the editor has cached account state.
struct WindsurfCredential: Equatable {
    let accountLabel: String?
}

enum WindsurfCredentialReader {
    static let apiKeyKey = "apiKey"
    static let emailKeys = ["email", "userEmail", "accountEmail"]

    static func credential(inAuth json: String) -> WindsurfCredential? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let apiKey = object[apiKeyKey] as? String,
              !apiKey.isEmpty
        else { return nil }
        return WindsurfCredential(accountLabel: accountLabel(in: object))
    }

    static func credential(inCachedPlan json: String) -> WindsurfCredential? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              hasPlanBounds(object)
        else { return nil }
        // A plan name is not an account: it changes with the subscription and
        // is shared by every user on it. Only an email identifies the account.
        return WindsurfCredential(accountLabel: accountLabel(in: object))
    }

    private static func hasPlanBounds(_ object: [String: Any]) -> Bool {
        if JSONAccess.string(object, key: "planStart") != nil,
           JSONAccess.string(object, key: "planEnd") != nil
        {
            return true
        }
        if JSONAccess.string(object, key: "plan_start") != nil,
           JSONAccess.string(object, key: "plan_end") != nil
        {
            return true
        }
        return dailyOrWeeklyMeters(in: object) != nil
    }

    private static func accountLabel(in object: [String: Any]) -> String? {
        for key in emailKeys {
            if let value = object[key] as? String, !value.isEmpty {
                return value
            }
        }
        return nil
    }

    static func dailyOrWeeklyMeters(in object: [String: Any]) -> (daily: Double?, weekly: Double?)? {
        let daily = remainingPercent(object, keys: [
            "dailyQuotaRemainingPercent",
            "daily_quota_remaining_percent",
        ])
        let weekly = remainingPercent(object, keys: [
            "weeklyQuotaRemainingPercent",
            "weekly_quota_remaining_percent",
        ])
        if daily != nil || weekly != nil {
            return (daily, weekly)
        }
        if let quotaUsage = object["quotaUsage"] as? [String: Any] {
            let dailyUsed = JSONAccess.double(quotaUsage, key: "daily")
                ?? JSONAccess.double(quotaUsage, key: "dailyPercent")
            let weeklyUsed = JSONAccess.double(quotaUsage, key: "weekly")
                ?? JSONAccess.double(quotaUsage, key: "weeklyPercent")
            if dailyUsed != nil || weeklyUsed != nil {
                return (dailyUsed, weeklyUsed)
            }
        }
        return nil
    }

    private static func remainingPercent(_ object: [String: Any], keys: [String]) -> Double? {
        for key in keys {
            if let value = JSONAccess.double(object, key: key) {
                return value
            }
        }
        return nil
    }
}
