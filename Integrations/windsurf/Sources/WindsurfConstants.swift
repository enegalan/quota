import Foundation
import PluginKit

/// Named values for the Windsurf provider plugin.
enum WindsurfConstants {
    static let providerID = "windsurf"
    static let displayName = "Windsurf"
    static let description =
        "Unofficial: reads the plan Windsurf caches locally in its editor state."

    static let stateDatabaseRelativePath =
        "Library/Application Support/Windsurf/User/globalStorage/state.vscdb"

    static let authStatusKey = "windsurfAuthStatus"
    static let cachedPlanInfoKey = "windsurf.settings.cachedPlanInfo"

    static let dailyBucketID = "daily"
    static let weeklyBucketID = "weekly"
    static let promptBucketID = "prompt"

    static let dailyDisplayName = "Daily"
    static let weeklyDisplayName = "Weekly"
    static let promptDisplayName = "Prompt credits"

    static let dailyMenuBarLabel = "1d"
    static let weeklyMenuBarLabel = "1w"

    static let dayWindow: TimeInterval = 24 * 60 * 60
    static let weekWindow: TimeInterval = 7 * 24 * 60 * 60

    static let limits: [ProviderLimit] = [
        ProviderLimit(
            id: dailyBucketID,
            name: dailyDisplayName,
            menuBarLabel: dailyMenuBarLabel,
            shownWhenUnavailable: true
        ),
        ProviderLimit(id: weeklyBucketID, name: weeklyDisplayName, menuBarLabel: weeklyMenuBarLabel),
        ProviderLimit(id: promptBucketID, name: promptDisplayName),
    ]

    static let suggestedRefreshIntervalSeconds = 300.0

    // Test overrides — never log their values
    static let stateDatabasePathEnvironment = "QUOTA_WINDSURF_STATE_DB"
    static let fixtureUsageEnvironment = "QUOTA_WINDSURF_USAGE_FIXTURE"
}
