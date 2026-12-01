import Foundation

/// Claude desktop's decrypted `oauth:tokenCache` / `oauth:tokenCacheV2` payload.
///
/// The cache is a map of account+scope keys to token records. Quota needs one
/// OAuth access token in the shape Claude Code writes, so this picks the best
/// record and rewrites it.
enum DesktopTokenCache {
    /// Scope fragment for Claude Code sessions — preferred when present.
    private static let claudeCodeScope = "claude_code"

    /// Scope fragment for inference — used when Claude Code is absent.
    private static let inferenceScope = "inference"

    /// A Claude Code-shaped credential JSON string, or nil when none usable.
    static func credentialJSON(from plain: String, now: Date = Date()) -> String? {
        guard let data = plain.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let record = preferredRecord(in: object, now: now),
              let token = record["token"] as? String,
              !token.isEmpty
        else {
            return nil
        }

        var payload: [String: Any] = [ClaudeCredentialReader.accessTokenKey: token]
        if let expiresAt = record["expiresAt"] {
            payload[ClaudeCredentialReader.expiresAtKey] = expiresAt
        }
        if let subscriptionType = record["subscriptionType"] as? String, !subscriptionType.isEmpty {
            payload[ClaudeCredentialReader.subscriptionTypeKey] = subscriptionType
        }
        if let email = record[ClaudeCredentialReader.emailKey] as? String, !email.isEmpty {
            payload[ClaudeCredentialReader.emailKey] = email
        }
        guard let encoded = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: encoded, encoding: .utf8)
        else {
            return nil
        }
        return json
    }

    /// The token record whose scopes best match Claude Code usage.
    ///
    /// Records without a usable access token, or already expired under the
    /// rule `TokenResolver` validates with, are dropped before the scope walk,
    /// so an empty or expired Claude Code entry cannot hide a good inference token.
    private static func preferredRecord(in object: [String: Any], now: Date) -> [String: Any]? {
        let entries: [(key: String, value: [String: Any])] = object.compactMap { key, value in
            guard let record = value as? [String: Any],
                  let token = record["token"] as? String,
                  !token.isEmpty
            else { return nil }
            if let expiry = ClaudeCredentialReader.expiry(from: record["expiresAt"]), expiry <= now {
                return nil
            }
            return (key, record)
        }
        if let match = entries.first(where: { $0.key.contains(claudeCodeScope) }) {
            return match.value
        }
        if let match = entries.first(where: { $0.key.contains(inferenceScope) }) {
            return match.value
        }
        return entries.first?.value
    }
}
