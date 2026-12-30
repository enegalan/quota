import Foundation
import Testing
@testable import Core
@testable import Platform
@testable import PluginKit

@Suite("Exclusion refresh")
struct ExclusionRefreshTests {
    private typealias Fixture = SyncFixture

    @Test("A stored exclusion survives a refresh that started before the save")
    func exclusionSurvivesInFlightRefresh() async throws {
        let now = Fixture.periodStart
        let reading = try Fixture.snapshot(updatedAt: now)
        let gate = FetchGate()
        let fetcher = GatedFetcher(gate: gate, result: .success(reading))
        let harness = try await Fixture.makeHarness(fetcher: fetcher, now: now)
        _ = try await harness.coordinator.refresh(quotaID: harness.quota.id)

        await gate.arm()
        let refresh = Task {
            try await harness.coordinator.refresh(quotaID: harness.quota.id)
        }
        await gate.waitUntilEntered()

        let today = LocalDate(date: now, calendar: Fixture.calendar)
        let stored = try #require(await harness.quotas.quota(id: harness.quota.id))
        try await harness.quotas.save(stored.withExcludedDates([today], updatedAt: now))
        await gate.open()
        _ = try await refresh.value

        let after = try #require(await harness.quotas.quota(id: harness.quota.id))
        #expect(after.excludedDates == [today])
        let plan = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        #expect(plan.allocation(on: today)?.percentage == 0)
    }

    @Test("Replanning from the stored reading applies exclusions without a new fetch")
    func replanFromStoredReadingAppliesExclusions() async throws {
        let now = Fixture.periodStart
        let reading = try Fixture.snapshot(updatedAt: now)
        let harness = try await Fixture.makeHarness(
            fetcher: ScriptedProvider(always: .success(reading)),
            now: now
        )
        _ = try await harness.coordinator.refresh(quotaID: harness.quota.id)
        let today = LocalDate(date: now, calendar: Fixture.calendar)
        let before = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        #expect((before.allocation(on: today)?.percentage ?? 0) > 0)

        let stored = try #require(await harness.quotas.quota(id: harness.quota.id))
        try await harness.quotas.save(stored.withExcludedDates([today], updatedAt: now))
        try await harness.coordinator.replanFromStoredReading(quotaID: harness.quota.id)

        let plan = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        #expect(plan.allocation(on: today)?.percentage == 0)
        let funded = plan.allocations.filter { $0.percentage > 0 }
        #expect(!funded.isEmpty)
    }

    @Test("A missing watched bucket still rebuilds the plan from the stored allowance")
    func missingBucketStillReplansExclusions() async throws {
        let now = Fixture.periodStart
        let reading = try Fixture.snapshot(updatedAt: now)
        let harness = try await Fixture.makeHarness(
            fetcher: ScriptedProvider(always: .success(reading)),
            now: now
        )
        _ = try await harness.coordinator.refresh(quotaID: harness.quota.id)
        let today = LocalDate(date: now, calendar: Fixture.calendar)
        let stored = try #require(await harness.quotas.quota(id: harness.quota.id))
        try await harness.quotas.save(
            stored
                .withBucketID("gone", updatedAt: now)
                .withExcludedDates([today], updatedAt: now)
        )

        try await harness.coordinator.replanFromStoredReading(quotaID: harness.quota.id)

        let plan = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        #expect(plan.allocation(on: today)?.percentage == 0)
        let funded = plan.allocations.filter { $0.percentage > 0 }
        #expect(!funded.isEmpty)
    }

    @Test("A fallback replan does not move the saved allowance onto another period")
    func fallbackKeepsAllowanceOnOriginalPeriod() async throws {
        let now = Fixture.periodStart
        let reading = try Fixture.snapshot(updatedAt: now)
        let harness = try await Fixture.makeHarness(
            fetcher: ScriptedProvider(always: .success(reading)),
            now: now
        )
        _ = try await harness.coordinator.refresh(quotaID: harness.quota.id)
        let before = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        let stored = try #require(await harness.quotas.quota(id: harness.quota.id))
        let nextPeriod = try Fixture.period(now.addingTimeInterval(86400 * 40), days: 30)
        try await harness.quotas.save(
            stored
                .withBucketID("gone", updatedAt: now)
                .withPeriod(nextPeriod, updatedAt: now)
        )

        try await harness.coordinator.replanFromStoredReading(quotaID: harness.quota.id)

        let after = try #require(await harness.plans.plan(quotaID: harness.quota.id))
        #expect(after.period == before.period)
        #expect(after.totalRemaining == before.totalRemaining)
        #expect(after.allocations == before.allocations)
    }
}

/// Holds a fetch open until the test has saved an exclusion.
private actor FetchGate {
    private var armed = false
    private var entered = false
    private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
    private var release: CheckedContinuation<Void, Never>?

    func arm() {
        armed = true
        entered = false
    }

    func enterIfArmed() async {
        guard armed else { return }
        entered = true
        enteredWaiters.forEach { $0.resume() }
        enteredWaiters.removeAll()
        await withCheckedContinuation { release = $0 }
    }

    func waitUntilEntered() async {
        if entered {
            return
        }
        await withCheckedContinuation { enteredWaiters.append($0) }
    }

    func open() {
        armed = false
        release?.resume()
        release = nil
    }
}

private struct GatedFetcher: UsageFetching {
    let gate: FetchGate
    let result: SyncResult

    func fetchUsage(
        providerID: ProviderID,
        accountLabel: String,
        localDate: LocalDate
    ) async -> UsageFetchOutcome {
        await gate.enterIfArmed()
        return UsageFetchOutcome(result: result)
    }
}
