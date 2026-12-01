import Foundation
import ProviderSupport

enum StateDatabase {
    static var defaultPath: URL {
        if let override = ProcessInfo.processInfo.environment[
            WindsurfConstants.stateDatabasePathEnvironment
        ], !override.isEmpty {
            return URL(fileURLWithPath: override)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(WindsurfConstants.stateDatabaseRelativePath)
    }

    static func readAuthStatus(at path: URL = defaultPath) throws -> String {
        try VSCodeStateDatabase.item(key: WindsurfConstants.authStatusKey, at: path)
    }

    static func readCachedPlan(at path: URL = defaultPath) throws -> String {
        try VSCodeStateDatabase.item(key: WindsurfConstants.cachedPlanInfoKey, at: path)
    }
}
