import Foundation
import ProviderSupport

/// Where Claude keeps its sign-in.
///
/// Three places, tried in order: Claude Code's credentials file, Claude Code's
/// keychain item, and the Claude desktop app's encrypted token cache. The
/// file is preferred so a machine that has both Claude Code sources is never
/// asked for keychain consent on every refresh. Nothing here is written — the
/// credential belongs to Claude, and Claude refreshes it. This plugin reads it
/// afresh on every call so a token that was just rotated is picked up on the
/// next refresh rather than a session later.
enum CredentialStore {
    /// The credentials file's path.
    static var credentialsFileURL: URL {
        if let override = ProcessInfo.processInfo.environment[
            ClaudeConstants.credentialsFileEnvironment
        ], !override.isEmpty {
            return URL(fileURLWithPath: override)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(ClaudeConstants.credentialsFileRelativePath)
    }

    /// Claude Code's configuration file, which names the signed-in account.
    static var configurationFileURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(ClaudeConstants.configurationFileRelativePath)
    }

    /// Claude desktop's config file, which holds the encrypted OAuth cache.
    static var desktopConfigURL: URL {
        if let override = ProcessInfo.processInfo.environment[
            ClaudeConstants.desktopConfigEnvironment
        ], !override.isEmpty {
            return URL(fileURLWithPath: override)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(ClaudeConstants.desktopConfigRelativePath)
    }

    /// The credential JSON from the keychain, or nil when there is none.
    ///
    /// The keychain item holds the same JSON the file holds, so the two are
    /// read through one reader and cannot drift apart.
    static func keychainCredentialJSON() -> String? {
        KeychainReader.password(service: ClaudeConstants.keychainServiceName)
    }

    /// The credential JSON from the file, or nil when there is none.
    static func fileCredentialJSON() -> String? {
        guard let data = try? Data(contentsOf: credentialsFileURL) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// A Claude Code-shaped credential JSON from the Claude desktop app.
    ///
    /// Nil when the app is not signed in, the Safe Storage password is missing,
    /// or the cache cannot be opened — those are sources that are not there,
    /// and Claude Code's own sources may still answer.
    static func desktopCredentialJSON(now: Date = Date()) -> String? {
        guard let encrypted = desktopEncryptedTokenCache(),
              let password = KeychainReader.password(
                  service: ClaudeConstants.safeStorageKeychainService,
                  account: ClaudeConstants.safeStorageKeychainAccount
              ),
              let plain = try? ElectronSafeStorage.reveal(encrypted, password: password)
        else {
            return nil
        }
        return DesktopTokenCache.credentialJSON(from: plain, now: now)
    }

    /// The account's email, as Claude Code's configuration file names it.
    ///
    /// Read from the configuration rather than guessed from the credential: the
    /// email is the one thing a user recognises an account by, and the
    /// credential file does not always carry it.
    static func accountLabel() -> String? {
        guard let data = try? Data(contentsOf: configurationFileURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let account = object[ClaudeCredentialReader.oauthAccountKey] as? [String: Any],
              let email = account[ClaudeCredentialReader.accountEmailKey] as? String,
              !email.isEmpty
        else { return nil }
        return email
    }

    /// The newest encrypted token-cache value in Claude desktop's config.
    private static func desktopEncryptedTokenCache() -> String? {
        guard let data = try? Data(contentsOf: desktopConfigURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return nil
        }
        for key in ClaudeConstants.desktopTokenCacheKeys {
            if let value = object[key] as? String, !value.isEmpty {
                return value
            }
        }
        return nil
    }
}
