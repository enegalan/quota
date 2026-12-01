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

    static func accountLabel(for credential: WindsurfCredential) -> String? {
        credential.accountLabel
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
