import Foundation
import Testing
@testable import App
@testable import Core
@testable import Platform

@Suite("NotificationChannel")
@MainActor
struct NotificationChannelTests {
    @Test func inAppAndSystemShareTheSameCondition() async throws {
        let fixture = try makeFixture()
        let settings = NotificationSettings(enabledKinds: [.limitReached])
        let request = NotificationPolicy.Request(
            summaries: [fixture.summary],
            conditions: [fixture.condition],
            settings: settings,
            now: fixture.now,
            calendar: fixture.calendar
        )
        let visible = NotificationPolicy.visible(request)
        let pending = NotificationPolicy.events(request)
        #expect(visible.map(\.kind) == [.limitReached])
        #expect(pending.map(\.kind) == [.limitReached])
        #expect(visible.map(\.condition) == pending.map(\.condition))

        let deliverer = RecordingNotificationDeliverer(isAvailable: true)
        let delivered = await deliverer.deliver(pending)
        #expect(delivered.map(\.condition) == visible.map(\.condition))
    }

    @Test func staleReadingStaysInAppOnly() throws {
        let fixture = try makeFixture()
        let staleSettings = NotificationSettings(enabledKinds: [.readingIsStale])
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
        let staleVisible = NotificationPolicy.visible(request)
        let stalePending = NotificationPolicy.events(request)
        #expect(staleVisible.map(\.kind) == [.readingIsStale])
        #expect(stalePending.isEmpty)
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
