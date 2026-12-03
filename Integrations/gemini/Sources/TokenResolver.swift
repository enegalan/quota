import Foundation
import ProviderSupport

/// Where the Gemini CLI's sign-in is, in the order its installation writes it.
enum TokenResolver {
    static func resolve(now: Date = Date()) throws -> ResolvedCredential<GeminiCredential> {
        try CredentialResolver.resolve(
            sources: credentialSources(),
            validate: { try validate($0, now: now) }
        )
    }

    static func accountLabel(for credential: GeminiCredential) -> String? {
        credential.accountLabel
    }

    private static func credentialSources() -> [(CredentialSource, () throws -> String?)] {
        [
            (.credentialsFile, { CredentialStore.oauthCredentialJSON() }),
            (.credentialsFile, { CredentialStore.alternateCredentialJSON() }),
        ]
    }

    private static func validate(_ json: String, now: Date) throws -> GeminiCredential {
        guard let credential = GeminiCredentialReader.credential(in: json) else {
            throw GeminiCredentialError.missingAccessToken
        }
        if credential.isExpired(now: now) {
            throw GeminiCredentialError.expired
        }
        return credential
    }
}
