import Foundation
import PluginKit

/// Named values for the Gemini CLI provider plugin.
enum GeminiConstants {
    static let providerID = "gemini"
    static let displayName = "Gemini CLI"
    static let description =
        "Unofficial: reads the Gemini CLI sign-in from ~/.gemini. "
            + "Usage is reported when a meter is available or from test fixtures."

    /// OAuth credentials the Gemini CLI writes after `gemini auth login`.
    static let oauthCredentialsRelativePath = ".gemini/oauth_creds.json"

    /// Alternate credential filename some builds use alongside the OAuth file.
    static let encryptedCredentialsRelativePath = ".gemini/gemini-credentials.json"

    static let monthlyBucketID = "monthly"
    static let monthlyDisplayName = "Monthly"
    static let monthlyMenuBarLabel = "1m"

    static let limits: [ProviderLimit] = [
        ProviderLimit(
            id: monthlyBucketID,
            name: monthlyDisplayName,
            menuBarLabel: monthlyMenuBarLabel
        ),
    ]

    /// Gemini limits are not polled from a documented public meter yet.
    static let suggestedRefreshIntervalSeconds = 300.0

    // Test overrides — never log their values
    static let credentialsFileEnvironment = "QUOTA_GEMINI_CREDENTIALS"
    static let fixtureUsageEnvironment = "QUOTA_GEMINI_USAGE_FIXTURE"
}
