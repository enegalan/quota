import Foundation
import Testing
@testable import QuotaPluginGemini

@Suite("Gemini credentials")
struct CredentialTests {
    @Test("The OAuth file is read at the root")
    func readsOAuthFile() throws {
        let credential = try #require(
            GeminiCredentialReader.credential(
                in: #"{"access_token":"ya29.token","refresh_token":"rt","expiry_date":2000000000000}"#
            )
        )
        #expect(credential.accessToken == "ya29.token")
        #expect(credential.isExpired(now: Date(timeIntervalSince1970: 1_700_000_000)) == false)
    }

    @Test("An expiry in milliseconds is read in milliseconds")
    func readsMilliseconds() throws {
        let credential = try #require(
            GeminiCredentialReader.credential(
                in: #"{"access_token":"token","expiry_date":2000000000000}"#
            )
        )
        #expect(credential.expiresAt == Date(timeIntervalSince1970: 2_000_000_000))
    }

    @Test("A file with no access token holds no credential")
    func refusesMissingToken() {
        #expect(GeminiCredentialReader.credential(in: #"{"refresh_token":"only"}"#) == nil)
    }
}
