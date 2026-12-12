import Foundation
import PluginKit
import ProviderSupport

/// Reading Codex's ChatGPT plan limits on the plugin's behalf.
enum UsageClient {
    /// Session that never follows redirects: a 3xx with the bearer still on
    /// the wire would otherwise land the token on a host the client did not ask
    /// for.
    private static let client = HTTPClient(
        session: redirectRefusingSession,
        userAgent: CodexConstants.userAgent
    )

    private static let redirectRefusingSession = URLSession(
        configuration: .ephemeral,
        delegate: RedirectRefusingDelegate.shared,
        delegateQueue: nil
    )

    /// The usage the account's ChatGPT plan reports.
    static func fetchUsage(credential: CodexCredential, localDate: String) throws -> UsageResult {
        if let fixture = HTTPFixture.object(
            environmentVariable: CodexConstants.fixtureUsageEnvironment
        ) {
            return try UsageNormaliser.usageResult(from: fixture, updatedAtDay: localDate)
        }

        let payload = try client.getJSON(
            CodexConstants.usageURL,
            headers: headers(for: credential)
        )
        let usage = try UsageNormaliser.usageResult(from: payload, updatedAtDay: localDate)
        guard let summary = payload["rate_limit_reset_credits"] as? [String: Any],
              let count = summary["available_count"] as? Int, count >= 0 else { return usage }
        if count == 0 {
            return UsageResult(quotas: usage.quotas, resetCredits: [])
        }
        guard let details = try? client.getJSON(CodexConstants.resetCreditsURL, headers: headers(for: credential)),
              let credits = resetCredits(from: details) else { return usage }
        return UsageResult(quotas: usage.quotas, resetCredits: credits)
    }

    static func resetCredits(from payload: [String: Any]) -> [ProviderResetCredit]? {
        guard let credits = payload["credits"] as? [[String: Any]] else { return nil }
        return credits.filter { $0["status"] as? String == "available" }.map { credit in
            ProviderResetCredit(
                id: (credit["id"] as? String).flatMap { $0.isEmpty ? nil : $0 },
                title: resetTitle(credit["title"] as? String),
                expiresAt: credit["expires_at"] as? String
            )
        }
    }

    private static func resetTitle(_ title: String?) -> String {
        switch title {
        case "Restablecimiento total (semanal + 5 h)": "Full reset (Weekly + 5 hr)"
        case .some(let title) where !title.isEmpty: title
        default: "Usage reset"
        }
    }

    static func redeemReset(
        credential: CodexCredential,
        request: ResetRedemptionRequest
    ) throws -> ResetRedemptionResult {
        let body = try JSONSerialization.data(withJSONObject: [
            "credit_id": request.creditID,
            "redeem_request_id": request.requestID,
        ])
        let response = try client.postJSON(
            CodexConstants.resetCreditsURL + "/consume", headers: headers(for: credential), body: body
        )
        guard let code = response["code"] as? String, let result = ResetRedemptionResult(rawValue: code) else {
            throw ProviderHTTPError.invalidResponse
        }
        return result
    }

    /// The request as the endpoint expects it.
    ///
    /// The bearer is the ChatGPT OAuth access token, and the account header
    /// routes to the workspace Codex selected. Neither is logged.
    private static func headers(for credential: CodexCredential) -> [String: String] {
        var headers = [
            "Authorization": "Bearer \(credential.accessToken)",
            "Accept": "application/json",
            "Accept-Language": "en-US,en;q=0.9",
        ]
        if let accountID = credential.accountID, !accountID.isEmpty {
            headers[CodexConstants.accountHeaderName] = accountID
        }
        return headers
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
