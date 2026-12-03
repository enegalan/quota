import Foundation
import PluginKit
import ProviderSupport

/// Why a credential could not be used.
enum GeminiCredentialError: Error, Equatable, ProviderFailure {
    case missingAccessToken
    case expired

    var providerError: ProviderError {
        ProviderError(code: .authenticationFailed)
    }
}

/// Gemini CLI OAuth credentials, as this plugin understands them.
struct GeminiCredential: Equatable {
    let accessToken: String
    let expiresAt: Date?
    let accountLabel: String?

    func isExpired(now: Date = Date()) -> Bool {
        guard let expiresAt else { return false }
        return expiresAt <= now
    }
}

/// Reads Gemini CLI OAuth JSON from the files it writes.
enum GeminiCredentialReader {
    static let accessTokenKey = "access_token"
    static let expiryKey = "expiry_date"
    static let refreshTokenKey = "refresh_token"
    static let emailKey = "email"

    static func credential(in json: String) -> GeminiCredential? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return credential(in: object)
    }

    static func credential(in object: [String: Any]) -> GeminiCredential? {
        guard let accessToken = object[accessTokenKey] as? String, !accessToken.isEmpty else {
            return nil
        }
        let expiry = expiryInstant(in: object)
        let email = (object[emailKey] as? String).flatMap { $0.isEmpty ? nil : $0 }
        return GeminiCredential(accessToken: accessToken, expiresAt: expiry, accountLabel: email)
    }

    static func expiryInstant(in object: [String: Any]) -> Date? {
        guard let raw = JSONAccess.double(object, key: expiryKey) else { return nil }
        let seconds = raw > 100_000_000_000 ? raw / 1000.0 : raw
        return Date(timeIntervalSince1970: seconds)
    }
}
