import Foundation
import Testing
@testable import App
@testable import Core
@testable import Platform

@Suite("NotificationChannel")
@MainActor
struct NotificationChannelTests {
    @Test func deliveredConditionIsTheHoldingOne() async throws {
        let fixture = try makeFixture()
        let settings = NotificationSettings(enabledKinds: [.limitReached])
        let request = NotificationPolicy.Request(
            summaries: [fixture.summary],
            conditions: [fixture.condition],
            settings: settings,
            now: fixture.now,
            calendar: fixture.calendar
        )
        let holding = NotificationPolicy.holding(request)
        let pending = NotificationPolicy.events(request)
        #expect(holding.map(\.kind) == [.limitReached])
        #expect(pending.map(\.kind) == [.limitReached])
        #expect(holding.map(\.condition) == pending.map(\.condition))

        let deliverer = RecordingNotificationDeliverer(isAvailable: true)
        let delivered = await deliverer.deliver(pending)
        #expect(delivered.map(\.condition) == holding.map(\.condition))
    }

    @Test func staleReadingNeitherHoldsNorDelivers() throws {
        let fixture = try makeFixture()
        let staleSettings = NotificationSettings(enabledKinds: [.limitReached])
        let staleSummary = QuotaSummary(
            quota: fixture.summary.quota,
            snapshot: try UsageSnapshot(
                updatedAt: fixture.now.addingTimeInterval(-(StalenessConstants.ageingAfter + 60)),
                buckets: try #require(fixture.summary.snapshot?.buckets)
            )
        )
        let request = NotificationPolicy.Request(
            summaries: [staleSummary],
            conditions: [fixture.condition],
            settings: staleSettings,
            now: fixture.now,
            calendar: fixture.calendar
        )
        // A stale figure is no claim: nothing holds, so nothing is forgotten
        // either — the record keeps it as unverifiable.
        #expect(NotificationPolicy.holding(request).isEmpty)
        #expect(NotificationPolicy.events(request).isEmpty)
        #expect(NotificationPolicy.unverifiableQuotaIDs(request) == [fixture.summary.quota.id])
    }

    private struct Fixture {
        let now: Date
        let calendar: Calendar
        let summary: QuotaSummary
        let condition: ProviderCondition
    }

    private func makeFixture() throws -> Fixture {
        let now = Date(timeIntervalSince1970: 1_720_000_000)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let start = now.addingTimeInterval(-7 * 24 * 60 * 60)
        let period = try QuotaPeriod(start: start, end: now.addingTimeInterval(7 * 24 * 60 * 60))
        let quota = try Quota(
            name: "Cursor",
            providerID: try ProviderID("cursor"),
            bucketID: "models",
            period: period,
            policy: .even,
            createdAt: start,
            updatedAt: start
        )
        let bucket = try UsageBucket(
            id: "models", displayName: "Models", usagePercentage: 100, period: period
        )
        let summary = QuotaSummary(
            quota: quota,
            snapshot: try UsageSnapshot(updatedAt: now, buckets: [bucket]),
            todayAllowance: TodayAllowance(
                date: LocalDate(date: now, calendar: calendar),
                suggested: 5,
                usedToday: 1
            )
        )
        return Fixture(
            now: now,
            calendar: calendar,
            summary: summary,
            condition: ProviderCondition(
                quotaID: quota.id, providerID: "cursor", need: .none, isEnabled: true
            )
        )
    }
}
