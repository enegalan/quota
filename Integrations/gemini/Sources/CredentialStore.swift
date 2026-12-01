import Foundation
import ProviderSupport

/// Where the Gemini CLI keeps its sign-in.
enum CredentialStore {
    static var oauthCredentialsURL: URL {
        if let override = ProcessInfo.processInfo.environment[
            GeminiConstants.credentialsFileEnvironment
        ], !override.isEmpty {
            return URL(fileURLWithPath: override)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(GeminiConstants.oauthCredentialsRelativePath)
    }

    static var alternateCredentialsURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(GeminiConstants.encryptedCredentialsRelativePath)
    }

    static func oauthCredentialJSON() -> String? {
        readJSON(at: oauthCredentialsURL)
    }

    static func alternateCredentialJSON() -> String? {
        readJSON(at: alternateCredentialsURL)
    }

    private static func readJSON(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
