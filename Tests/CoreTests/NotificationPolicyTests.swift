import Foundation
import Testing
@testable import Core

@Suite("NotificationPolicy")
struct NotificationPolicyTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private let now = Date(timeIntervalSince1970: 1_720_000_000)

    @Test func limitReachedFiresOnlyAtFullUsage() throws {
        let exhausted = try summary(usage: 100, suggested: 5, usedToday: 1)
        let partial = try summary(usage: 80, suggested: 5, usedToday: 1)
        let settings = NotificationSettings(enabledKinds: [.limitReached])
        let exhaustedEvents = NotificationPolicy.events(request(
            summaries: [exhausted],
            conditions: [enabled(for: exhausted)],
            settings: settings,
            alreadyAnnounced: [:],
            now: now
        ))
        let partialEvents = NotificationPolicy.events(request(
            summaries: [partial],
            conditions: [enabled(for: partial)],
            settings: settings,
            alreadyAnnounced: [:],
            now: now
        ))
        #expect(exhaustedEvents.map(\.kind) == [.limitReached])
        #expect(exhaustedEvents.map(\.providerID) == [exhausted.quota.providerID.rawValue])
        #expect(partialEvents.isEmpty)
    }

    @Test func alreadyAnnouncedConditionProducesNothing() throws {
        let summary = try summary(usage: 100, suggested: 5, usedToday: 1)
        let settings = NotificationSettings(enabledKinds: [.limitReached])
        let first = NotificationPolicy.events(request(
            summaries: [summary],
            conditions: [enabled(for: summary)],
            settings: settings,
            alreadyAnnounced: [:],
            now: now
        ))
        #expect(first.count == 1)
        let key = NotificationPolicy.announcementKey(quotaID: summary.quota.id, kind: .limitReached)
        let second = NotificationPolicy.events(request(
            summaries: [summary],
            conditions: [enabled(for: summary)],
            settings: settings,
            alreadyAnnounced: [key: first[0].condition],
            now: now
        ))
        #expect(second.isEmpty)
    }

    @Test func staleReadingProducesNoUsageEvent() throws {
        let staleInstant = now.addingTimeInterval(-(StalenessConstants.ageingAfter + 60))
        let summary = try summary(usage: 100, suggested: 5, usedToday: 1, updatedAt: staleInstant)
        let settings = NotificationSettings(enabledKinds: [.limitReached])
        let events = NotificationPolicy.events(request(
            summaries: [summary],
            conditions: [enabled(for: summary)],
            settings: settings,
            alreadyAnnounced: [:],
            now: now
        ))
        #expect(events.isEmpty)
        let holding = NotificationPolicy.holding(request(
            summaries: [summary],
            conditions: [enabled(for: summary)],
            settings: settings,
            now: now
        ))
        #expect(holding.isEmpty)
    }

    @Test func disabledProviderProducesNothing() throws {
        let summary = try summary(usage: 100, suggested: 5, usedToday: 1)
        var condition = enabled(for: summary)
        condition = ProviderCondition(
            quotaID: condition.quotaID,
            providerID: condition.providerID,
            need: .none,
            isEnabled: false
        )
        let events = NotificationPolicy.events(request(
            summaries: [summary],
            conditions: [condition],
            settings: NotificationSettings(enabledKinds: [.limitReached]),
            alreadyAnnounced: [:],
            now: now
        ))
        #expect(events.isEmpty)
    }

    @Test func nightTimeConditionsAreDelivered() throws {
        // 23:00 UTC: the application has no quiet hours; Focus is the system's job.
        let quietNow = try #require(calendar.date(bySettingHour: 23, minute: 0, second: 0, of: now))
        let exhausted = try summary(usage: 100, suggested: 5, usedToday: 4, at: quietNow)
        let day = try summary(usage: 10, suggested: 10, usedToday: 9.5, at: quietNow)
        let settings = NotificationSettings(
            enabledKinds: [.limitReached, .dailyShareNearlySpent],
            dailyShareThreshold: 0.1
        )
        let events = NotificationPolicy.events(request(
            summaries: [exhausted, day],
            conditions: [enabled(for: exhausted), enabled(for: day)],
            settings: settings,
            alreadyAnnounced: [:],
            now: quietNow
        ))
        #expect(Set(events.map(\.kind)) == [.limitReached, .dailyShareNearlySpent])
    }

    @Test func legacyReadingIsStaleKindIsDropped() throws {
        let json = Data(#"{"enabledKinds":["limitReached","readingIsStale"],"dailyShareThreshold":0.1}"#.utf8)
        let settings = try JSONDecoder().decode(NotificationSettings.self, from: json)
        #expect(settings.enabledKinds == [.limitReached])
    }

    @Test func legacyQuietHoursKeyIsIgnored() throws {
        let json = Data(
            #"{"enabledKinds":["limitReached"],"dailyShareThreshold":0.2,"quietHours":{"startHour":22,"endHour":8}}"#
                .utf8
        )
        let settings = try JSONDecoder().decode(NotificationSettings.self, from: json)
        #expect(settings.enabledKinds == [.limitReached])
        #expect(settings.dailyShareThreshold == 0.2)
    }

    @Test func providerNeedsActionFiresOnAuth() throws {
        let summary = try summary(usage: 10, suggested: 5, usedToday: 1)
        let condition = ProviderCondition(
            quotaID: summary.quota.id,
            providerID: summary.quota.providerID.rawValue,
            need: .authenticationExpired,
            isEnabled: true
        )
        let events = NotificationPolicy.events(request(
            summaries: [summary],
            conditions: [condition],
            settings: NotificationSettings(enabledKinds: [.providerNeedsAction]),
            alreadyAnnounced: [:],
            now: now
        ))
        #expect(events.map(\.kind) == [.providerNeedsAction])
    }

    // MARK: - Fixtures

    private func request(
        summaries: [QuotaSummary],
        conditions: [ProviderCondition],
        settings: NotificationSettings,
        alreadyAnnounced: [String: String] = [:],
        now: Date? = nil
    ) -> NotificationPolicy.Request {
        NotificationPolicy.Request(
            summaries: summaries,
            conditions: conditions,
            settings: settings,
            alreadyAnnounced: alreadyAnnounced,
            now: now ?? self.now,
            calendar: calendar
        )
    }

    private func enabled(for summary: QuotaSummary) -> ProviderCondition {
        ProviderCondition(
            quotaID: summary.quota.id,
            providerID: summary.quota.providerID.rawValue,
            need: .none,
            isEnabled: true
        )
    }

    private func summary(
        usage: Double,
        suggested: Double,
        usedToday: Double?,
        updatedAt: Date? = nil,
        at reference: Date? = nil
    ) throws -> QuotaSummary {
        let instant = reference ?? now
        let start = instant.addingTimeInterval(-7 * 24 * 60 * 60)
        let end = instant.addingTimeInterval(7 * 24 * 60 * 60)
        let period = try QuotaPeriod(start: start, end: end)
        let quota = try Quota(
            name: "Cursor",
            providerID: try ProviderID("cursor"),
            bucketID: "models",
            period: period,
            policy: .even,
            createdAt: start,
            updatedAt: start
        )
        let snapshot = try UsageSnapshot(
            updatedAt: updatedAt ?? instant,
            buckets: [
                try UsageBucket(
                    id: "models",
                    displayName: "Models",
                    usagePercentage: usage,
                    period: period
                ),
            ]
        )
        let today = LocalDate(date: instant, calendar: calendar)
        let allowance = TodayAllowance(date: today, suggested: suggested, usedToday: usedToday)
        return QuotaSummary(
            quota: quota,
            snapshot: snapshot,
            todayAllowance: allowance
        )
    }
}
