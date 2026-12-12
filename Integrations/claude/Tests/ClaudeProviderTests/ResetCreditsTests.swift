import Testing
@testable import QuotaPluginClaude

struct ResetCreditsTests {
    @Test func distinguishesUnavailableFromEmpty() {
        #expect(UsageClient.resetCredits(from: [:]) == nil)
        #expect(UsageClient.resetCredits(from: ["cedar_ember": ["eligible": false, "grants": []]]) == nil)
        #expect(UsageClient.resetCredits(from: ["cedar_ember": ["eligible": true, "grants": []]])?.isEmpty == true)
    }

    @Test func reportsActualGrantsAndDisablesPausedOnes() throws {
        let credits = try #require(UsageClient.resetCredits(from: ["cedar_ember": [
            "eligible": true,
            "grants": [
                ["id": "first", "label": "Free limit reset", "resets_left": 2, "usable_now": true, "paused": false],
                ["id": "second", "resets_left": 1, "usable_now": false, "paused": true],
                ["id": "spent", "resets_left": 0],
            ],
        ]]))
        #expect(credits.count == 3)
        #expect(credits[0].id == "first")
        #expect(credits[1].id == "first")
        #expect(credits[2].id == nil)
    }
}
