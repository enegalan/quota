import Core
import Foundation
import Platform
import PluginKit
import Testing
@testable import App

@Suite("Quota excluded days")
@MainActor
struct QuotaExcludedDaysTests {
    @Test("Excluded days persist on the quota")
    func excludedDaysPersist() async throws {
        let model = QuotaCreationFixture.model()
        _ = await model.createQuota(
            named: "Work",
            providerID: QuotaCreationFixture.providerID,
            bucketID: nil,
            period: nil,
            policy: .even
        )
        let id = try #require(model.presentations.first?.id)
        let excluded = try LocalDate(year: 2026, month: 3, day: 20)

        await model.excludeDates(quotaID: id, dates: [excluded])

        #expect(model.presentations.first?.summary.quota.excludedDates == [excluded])
    }

    @Test("A later exclusion keeps the days already stored")
    func laterExclusionKeepsStoredDays() async throws {
        let model = QuotaCreationFixture.model()
        _ = await model.createQuota(
            named: "Work",
            providerID: QuotaCreationFixture.providerID,
            bucketID: nil,
            period: nil,
            policy: .even
        )
        let id = try #require(model.presentations.first?.id)
        let first = try LocalDate(year: 2026, month: 3, day: 20)
        let second = try LocalDate(year: 2026, month: 3, day: 21)

        await model.excludeDates(quotaID: id, dates: [first])
        await model.excludeDates(quotaID: id, dates: [second])

        #expect(model.presentations.first?.summary.quota.excludedDates == [first, second])
    }

    @Test("A failed refresh still rebuilds the plan after excluding today")
    func failedRefreshStillReplansExclusions() async throws {
        let store = CodableStore.inMemory()
        try await store.saveProviders([
            ProviderRecord(
                providerID: try ProviderID(QuotaCreationFixture.providerID),
                displayName: QuotaCreationFixture.providerName,
                installedVersion: "1.0.0",
                authenticatedAccountLabel: "work@example.com"
            ),
        ])
        let fetcher = ControllableFetcher(snapshot: try marchSnapshot())
        let environment = AppEnvironment.preview(
            store: store,
            available: QuotaCreationFixture.available(),
            fetcher: fetcher,
            now: SummaryFixture.reference,
            calendar: QuotaCreationFixture.calendar
        )
        let model = AppModel(environment: environment)
        _ = await model.createQuota(
            named: "Work",
            providerID: QuotaCreationFixture.providerID,
            bucketID: nil,
            period: nil,
            policy: .even
        )
        let presentation = try #require(model.presentations.first)
        let today = LocalDate(date: SummaryFixture.reference, calendar: QuotaCreationFixture.calendar)
        #expect((presentation.summary.todayAllowance?.suggested ?? 0) > 0)

        await fetcher.failSubsequentReads()
        await model.excludeDates(quotaID: presentation.id, dates: [today])

        let updated = try #require(model.presentations.first)
        #expect(updated.summary.quota.excludedDates == [today])
        #expect(updated.summary.todayAllowance?.suggested == 0)
    }

    private func marchSnapshot() throws -> UsageSnapshot {
        let calendar = QuotaCreationFixture.calendar
        let start = try #require(try LocalDate(year: 2026, month: 3, day: 1).date(calendar: calendar))
        let end = try #require(try LocalDate(year: 2026, month: 4, day: 1).date(calendar: calendar))
        return try UsageSnapshot(
            updatedAt: SummaryFixture.reference,
            buckets: [
                try UsageBucket(
                    id: "primary",
                    displayName: "Primary",
                    usagePercentage: 40,
                    period: try QuotaPeriod(start: start, end: end)
                ),
            ]
        )
    }
}

/// Answers until the test asks later reads to fail.
private actor ControllableFetcher: UsageFetching {
    private var failing = false
    private let snapshot: UsageSnapshot

    init(snapshot: UsageSnapshot) {
        self.snapshot = snapshot
    }

    func failSubsequentReads() {
        failing = true
    }

    func fetchUsage(
        providerID: ProviderID,
        accountLabel: String,
        localDate: LocalDate
    ) async -> UsageFetchOutcome {
        if failing {
            return .failure(
                SyncFailure(
                    code: .networkUnavailable,
                    message: "offline",
                    occurredAt: SummaryFixture.reference
                )
            )
        }
        return .success(snapshot)
    }
}
