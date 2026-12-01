import Foundation
import PluginKit
import ProviderSupport
import Testing
@testable import QuotaPluginGemini

@Suite("Gemini usage normalisation")
struct UsageNormalisationTests {
    private let day = "2026-04-08"

    @Test("The monthly bucket carries the billing window")
    func monthlyWindow() throws {
        let result = try UsageNormaliser.usageResult(
            from: try GeminiFixture.json("gemini-usage"),
            updatedAtDay: day
        )
        let bucket = try #require(result.quotas.first { $0.bucketID == "monthly" })
        #expect(bucket.usagePercentage == 42.5)
        #expect(bucket.periodStart == "2026-04-01T00:00:00Z")
        #expect(bucket.periodEnd == "2026-04-30T23:59:59Z")
        #expect(bucket.updatedAt == day)
    }

    @Test("A payload without a meter is refused")
    func refusesEmptyPayload() {
        #expect(throws: UsageDataError.self) {
            try UsageNormaliser.usageResult(from: [:], updatedAtDay: day)
        }
    }
}
