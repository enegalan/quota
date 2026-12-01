import Foundation
import PluginKit
import ProviderSupport

/// Reading Gemini usage on the plugin's behalf.
enum UsageClient {
    /// Usage for the signed-in Gemini CLI account, when a meter exists.
    static func fetchUsage(credential: GeminiCredential, localDate: String) throws -> UsageResult {
        if let fixture = HTTPFixture.object(environmentVariable: GeminiConstants.fixtureUsageEnvironment) {
            return try UsageNormaliser.usageResult(from: fixture, updatedAtDay: localDate)
        }

        if let cached = CachedUsageSnapshot.object() {
            return try UsageNormaliser.usageResult(from: cached, updatedAtDay: localDate)
        }

        _ = credential
        throw ProviderError(code: .nothingToReport)
    }
}

/// Optional local snapshot some tooling may leave under ~/.gemini for offline meters.
private enum CachedUsageSnapshot {
    static let relativePath = ".gemini/quota_usage_snapshot.json"

    static func object() -> [String: Any]? {
        let url = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(relativePath)
        guard let data = try? Data(contentsOf: url),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return object
    }
}
