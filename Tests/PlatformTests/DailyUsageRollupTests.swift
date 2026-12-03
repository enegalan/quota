import Foundation
import Testing
@testable import Core
@testable import Platform

@Suite("DailyUsageRollup")
struct DailyUsageRollupTests {
    @Test func dayIsWrittenOnceWhenItEnds() async throws {
        let store = CodableStore.inMemory()
        let repository = DailyUsageRepository(store: store)
        let quotaID = UUID()
        let date = try LocalDate(year: 2024, month: 6, day: 10)
        let first = DailyUsageRecord(
            quotaID: quotaID,
            bucketID: "m",
            accountLabel: "a",
            date: date,
            measurement: .exact(4)
        )
        try await repository.finalizeDays([first])
        let second = DailyUsageRecord(
            quotaID: quotaID,
            bucketID: "m",
            accountLabel: "a",
            date: date,
            measurement: .exact(9)
        )
        try await repository.finalizeDays([second])
        let records = try await repository.records(
            quotaID: quotaID, bucketID: "m", accountLabel: "a"
        )
        #expect(records.count == 1)
        #expect(records[0].measurement == .exact(4))
    }

    @Test func unknownDayIsStoredAsUnknown() async throws {
        let store = CodableStore.inMemory()
        let repository = DailyUsageRepository(store: store)
        let date = try LocalDate(year: 2024, month: 6, day: 10)
        try await repository.finalizeDays([
            DailyUsageRecord(
                quotaID: UUID(),
                bucketID: "m",
                accountLabel: "a",
                date: date,
                measurement: .unknown
            ),
        ])
        let all = try await repository.all()
        #expect(all[0].measurement == .unknown)
        #expect(all[0].measurement.amount == nil)
    }

    @Test func plannedShareCapturedAtDayStartSurvivesFinalize() async throws {
        let store = CodableStore.inMemory()
        let repository = DailyUsageRepository(store: store)
        let quotaID = UUID()
        let date = try LocalDate(year: 2024, month: 6, day: 10)
        try await repository.capturePlanned(
            quotaID: quotaID,
            bucketID: "m",
            accountLabel: "a",
            date: date,
            plannedPercentage: 4.2
        )
        try await repository.finalizeDays([
            DailyUsageRecord(
                quotaID: quotaID,
                bucketID: "m",
                accountLabel: "a",
                date: date,
                measurement: .exact(6.1)
            ),
        ])
        let records = try await repository.records(
            quotaID: quotaID, bucketID: "m", accountLabel: "a"
        )
        #expect(records[0].measurement == .exact(6.1))
        #expect(records[0].plannedPercentage == 4.2)
    }
}
