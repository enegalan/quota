import Foundation
import PluginKit
import ProviderSupport

/// Reading Claude's limits on the plugin's behalf.
enum UsageClient {
    /// Session that never follows redirects: a 3xx with the bearer still on
    /// the wire would otherwise land the token on a host the client did not ask
    /// for. Non-2xx answers, including those 3xx responses, stay
    /// `invalidResponse` through `HTTPClient`.
    private static let client = HTTPClient(
        session: redirectRefusingSession,
        userAgent: ClaudeConstants.userAgent
    )

    private static let resetClient = HTTPClient(
        session: redirectRefusingSession,
        userAgent: "claude-cli/2.1.316 (external, cli)"
    )

    private static let redirectRefusingSession = URLSession(
        configuration: .ephemeral,
        delegate: RedirectRefusingDelegate.shared,
        delegateQueue: nil
    )

    /// The usage the account's subscription reports.
    static func fetchUsage(credential: ClaudeCredential, localDate: String) throws -> UsageResult {
        if let fixture = HTTPFixture.object(
            environmentVariable: ClaudeConstants.fixtureUsageEnvironment
        ) {
            let usage = try UsageNormaliser.usageResult(from: fixture, updatedAtDay: localDate)
            return UsageResult(quotas: usage.quotas, resetCredits: resetCredits(from: fixture))
        }

        let payload = try client.getJSON(
            ClaudeConstants.usageURL,
            headers: headers(for: credential)
        )
        let usage = try UsageNormaliser.usageResult(from: payload, updatedAtDay: localDate)
        let resets = try? resetClient.getJSON(
            ClaudeConstants.usageURL + "?cedar_ember=1",
            headers: headers(for: credential)
        )
        return UsageResult(quotas: usage.quotas, resetCredits: resets.flatMap(resetCredits(from:)))
    }

    static func resetCredits(from payload: [String: Any]) -> [ProviderResetCredit]? {
        guard let program = payload["cedar_ember"] as? [String: Any],
              program["eligible"] as? Bool == true,
              let grants = program["grants"] as? [[String: Any]] else { return nil }
        return grants.flatMap { grant -> [ProviderResetCredit] in
            guard let count = grant["resets_left"] as? Int, count > 0 else { return [] }
            let usable = grant["usable_now"] as? Bool == true && grant["paused"] as? Bool != true
            let credit = ProviderResetCredit(
                id: usable ? grant["id"] as? String : nil,
                title: grant["label"] as? String ?? "Limit reset",
                expiresAt: grant["ends_at"] as? String
            )
            return Array(repeating: credit, count: min(count, 100))
        }
    }

    static func redeemReset(
        credential: ClaudeCredential,
        request: ResetRedemptionRequest
    ) throws -> ResetRedemptionResult {
        let profile = try resetClient.getJSON(
            "https://api.anthropic.com/api/oauth/profile",
            headers: headers(for: credential)
        )
        guard let organization = profile["organization"] as? [String: Any],
              let id = organization["uuid"] as? String, UUID(uuidString: id) != nil
        else {
            throw ProviderError(code: .invalidResponse)
        }
        let body = try JSONSerialization.data(withJSONObject: [
            "program": "cedar_ember", "grant_id": request.creditID, "request_id": request.requestID,
        ])
        let response = try resetClient.postJSON(
            "https://api.anthropic.com/api/organizations/\(id)/reset_rate_limits",
            headers: headers(for: credential), body: body
        )
        switch response["result"] as? String {
        case "reset": return .reset
        case "already_used": return .alreadyRedeemed
        case "not_limited": return .nothingToReset
        case "ineligible", "unavailable": return .noCredit
        case "cooldown": return .cooldown
        default: throw ProviderError(code: .invalidResponse)
        }
    }

    /// The request as the endpoint expects it.
    ///
    /// The bearer token is the account's own, and the beta header is what
    /// tells the endpoint this is the OAuth surface rather than the API one.
    /// The token is never logged and never leaves this header.
    private static func headers(for credential: ClaudeCredential) -> [String: String] {
        [
            "Authorization": "Bearer \(credential.accessToken)",
            ClaudeConstants.betaHeaderName: ClaudeConstants.betaHeaderValue,
            "Accept": "application/json",
            "Content-Type": "application/json",
        ]
    }
}

/// Refuses every redirect so an OAuth bearer is never replayed onto a new URL.
private final class RedirectRefusingDelegate: NSObject, URLSessionTaskDelegate {
    static let shared = RedirectRefusingDelegate()

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}
