import Foundation
import ProviderSupport

/// Where Claude Code's sign-in is, in the order its own installation writes it.
///
/// The walk over the sources and the refusal to cache any of it are
/// `CredentialResolver`'s; which files and which keychain service Claude Code
/// uses are this plugin's alone.
enum TokenResolver {
    /// The credential, resolved afresh on every call.
    ///
    /// Read again on every refresh rather than remembered, so a token Claude
    /// Code has rotated is picked up on the next reading rather than a session
    /// later. A rejection surfaces as `ResolutionError`, which already reports
    /// *no credential here* as a sign-in and *a credential that was refused* as
    /// a failed one.
    static func resolve(now: Date = Date()) throws -> ResolvedCredential<ClaudeCredential> {
        try CredentialResolver.resolve(
            sources: credentialSources(now: now),
            validate: { try validate($0, now: now) }
        )
    }

    /// The credential as a labelled value, for the interface to show.
    ///
    /// The label is the account's email where Claude Code names one, and the
    /// plan where it does not: both are things a user recognises their
    /// subscription by, and the token is neither.
    static func accountLabel(for credential: ClaudeCredential) -> String? {
        credential.accountLabel ?? credential.subscriptionType
    }

    /// The sources Claude leaves on disk or in the keychain.
    ///
    /// Claude Code's credentials file is tried first: it holds the same JSON
    /// the keychain does, and reading it never asks the OS for consent. The
    /// Claude Code keychain is next. Claude desktop's encrypted token cache is
    /// last, for accounts signed into the app but not the CLI.
    ///
    /// Claude Code sources are annotated with the configuration-file email.
    /// Desktop credentials are not: that email belongs to Claude Code's config
    /// and must not label a desktop-only sign-in.
    private static func credentialSources(now: Date) -> [(CredentialSource, () throws -> String?)] {
        [
            (.credentialsFile, { annotatedClaudeCodeJSON(CredentialStore.fileCredentialJSON()) }),
            (.keychain, { annotatedClaudeCodeJSON(CredentialStore.keychainCredentialJSON()) }),
            (.desktopApp, { CredentialStore.desktopCredentialJSON(now: now) }),
        ]
    }

    /// Claude Code JSON with the configuration account email merged in when known.
    private static func annotatedClaudeCodeJSON(_ json: String?) -> String? {
        guard let json else { return nil }
        guard let label = CredentialStore.accountLabel(),
              let data = json.data(using: .utf8),
              var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return json
        }
        if var block = object[ClaudeCredentialReader.oauthKey] as? [String: Any] {
            if !hasEmail(block) {
                block[ClaudeCredentialReader.emailKey] = label
                object[ClaudeCredentialReader.oauthKey] = block
            }
        } else if !hasEmail(object) {
            object[ClaudeCredentialReader.emailKey] = label
        }
        guard let encoded = try? JSONSerialization.data(withJSONObject: object),
              let annotated = String(data: encoded, encoding: .utf8)
        else {
            return json
        }
        return annotated
    }

    /// Whether the object carries a nonempty email string; null, non-string and
    /// empty values count as missing.
    private static func hasEmail(_ object: [String: Any]) -> Bool {
        guard let email = object[ClaudeCredentialReader.emailKey] as? String else { return false }
        return !email.isEmpty
    }

    /// Reads one source's JSON into a credential, or refuses it.
    ///
    /// The expiry is checked here rather than at the call site because a token
    /// that has expired is not a credential: presenting it would be answered
    /// with a rejection that says nothing about which of the two problems it
    /// was. Account labels come only from the JSON (Claude Code annotation or
    /// desktop subscription metadata), never from a cross-source overlay here.
    private static func validate(_ json: String, now: Date) throws -> ClaudeCredential {
        guard let credential = ClaudeCredentialReader.credential(in: json) else {
            throw ClaudeCredentialError.missingAccessToken
        }
        if credential.isExpired(now: now) {
            throw ClaudeCredentialError.expired
        }
        return credential
    }
}
