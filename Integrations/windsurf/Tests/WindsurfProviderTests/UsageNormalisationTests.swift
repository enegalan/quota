import Foundation
import PluginKit
import Testing
@testable import QuotaPluginWindsurf

@Suite("Windsurf usage normalisation")
struct UsageNormalisationTests {
    private let day = "2026-04-08"

    @Test("Daily usage is derived from remaining percent")
    func dailyBucket() throws {
        let result = try UsageNormaliser.usageResult(
            from: try WindsurfFixture.json("windsurf-usage"),
            updatedAtDay: day
        )
        let bucket = try #require(result.quotas.first { $0.bucketID == "daily" })
        #expect(bucket.usagePercentage == 30.0)
        #expect(bucket.periodEnd == "2026-04-09T00:00:00Z")
    }

    @Test("Weekly usage is derived from remaining percent")
    func weeklyBucket() throws {
        let result = try UsageNormaliser.usageResult(
            from: try WindsurfFixture.json("windsurf-usage"),
            updatedAtDay: day
        )
        let bucket = try #require(result.quotas.first { $0.bucketID == "weekly" })
        #expect(bucket.usagePercentage == 45.0)
        #expect(bucket.periodEnd == "2026-04-14T12:00:00Z")
    }

    @Test("Message counters become a prompt bucket when quotas are absent")
    func promptFallback() throws {
        let result = try UsageNormaliser.usageResult(
            from: [
                "planStart": "2026-04-01T00:00:00Z",
                "planEnd": "2026-04-30T23:59:59Z",
                "usage": ["usedMessages": 100, "messages": 400],
            ],
            updatedAtDay: day
        )
        let bucket = try #require(result.quotas.first { $0.bucketID == "prompt" })
        #expect(bucket.usagePercentage == 25.0)
        #expect(bucket.periodEnd == "2026-04-30T23:59:59Z")
    }
}
