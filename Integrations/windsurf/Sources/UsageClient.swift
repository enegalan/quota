import Foundation
import PluginKit
import ProviderSupport

/// Reading Windsurf's cached plan on the plugin's behalf.
enum UsageClient {
    static func fetchUsage(localDate: String) throws -> UsageResult {
        if let fixture = HTTPFixture.object(environmentVariable: WindsurfConstants.fixtureUsageEnvironment) {
            return try UsageNormaliser.usageResult(from: fixture, updatedAtDay: localDate)
        }

        let cached = try StateDatabase.readCachedPlan()
        guard let data = cached.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            throw ProviderError(code: .nothingToReport)
        }
        return try UsageNormaliser.usageResult(from: object, updatedAtDay: localDate)
    }
}
