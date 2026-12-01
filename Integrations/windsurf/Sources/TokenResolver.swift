import Foundation
import ProviderSupport

/// Where Windsurf's cached sign-in is, in the order this plugin trusts it.
enum TokenResolver {
    static func resolve() throws -> ResolvedCredential<WindsurfCredential> {
        try CredentialResolver.resolve(
            sources: credentialSources(),
            validate: validate
        )
    }

    /// The first nonempty account label any valid source carries.
    ///
    /// Starts with the credential that resolved, then walks the remaining
    /// sources: a session marker without an email does not mean the editor has
    /// no account name cached elsewhere.
    static func accountLabel(for credential: WindsurfCredential) -> String? {
        if let label = nonEmpty(credential.accountLabel) {
            return label
        }
        for (_, read) in credentialSources() {
            guard let json = try? read(), !json.isEmpty,
                  let candidate = try? validate(json),
                  let label = nonEmpty(candidate.accountLabel)
            else { continue }
            return label
        }
        return nil
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value, !value.isEmpty else { return nil }
        return value
    }

    private static func credentialSources() -> [(CredentialSource, () throws -> String?)] {
        [
            (.stateDatabase, {
                try? StateDatabase.readAuthStatus()
            }),
            (.stateDatabase, {
                try? StateDatabase.readCachedPlan()
            }),
        ]
    }

    private static func validate(_ json: String) throws -> WindsurfCredential {
        if let credential = WindsurfCredentialReader.credential(inAuth: json) {
            return credential
        }
        if let credential = WindsurfCredentialReader.credential(inCachedPlan: json) {
            return credential
        }
        throw WindsurfCredentialError.missingSession
    }
}
