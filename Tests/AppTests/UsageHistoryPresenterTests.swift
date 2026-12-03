import Foundation
import Testing
@testable import App
@testable import Core
@testable import Platform

@Suite("UsageHistoryPresenter")
struct UsageHistoryPresenterTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    @Test func chartOmitsUnmeasuredDays() throws {
        let start = try LocalDate(year: 2024, month: 6, day: 1)
        let end = try LocalDate(year: 2024, month: 6, day: 3)
        let endDay = try #require(end.date(calendar: calendar))
        let period = try QuotaPeriod(
            start: try #require(start.date(calendar: calendar)),
            end: try #require(calendar.date(byAdding: .day, value: 1, to: endDay))
        )
        let quotaID = UUID()
        let records = [
            DailyUsageRecord(
                quotaID: quotaID, bucketID: "m", accountLabel: "a",
                date: start, measurement: .exact(4)
            ),
            DailyUsageRecord(
                quotaID: quotaID, bucketID: "m", accountLabel: "a",
                date: try LocalDate(year: 2024, month: 6, day: 2),
                measurement: .unknown
            ),
            DailyUsageRecord(
                quotaID: quotaID, bucketID: "m", accountLabel: "a",
                date: end, measurement: .exact(6)
            ),
        ]
        let presentation = present(
            records: records,
            period: period,
            reference: try #require(end.date(calendar: calendar))
        )
        #expect(presentation.bars.map(\.date) == [start, end])
        #expect(presentation.measuredDayCount == 2)
        #expect(presentation.unmeasuredDayCount == 1)
        #expect(presentation.averagePercentage == 5)
    }

    @Test func historyKeepsPlannedShareAndDetectsOveruse() throws {
        let day = try LocalDate(year: 2024, month: 6, day: 10)
        let dayStart = try #require(day.date(calendar: calendar))
        let period = try QuotaPeriod(
            start: dayStart,
            end: try #require(calendar.date(byAdding: .day, value: 2, to: dayStart))
        )
        let records = [
            DailyUsageRecord(
                quotaID: UUID(), bucketID: "m", accountLabel: "a",
                date: day, measurement: .exact(3.5), plannedPercentage: 4
            ),
        ]
        let presentation = present(
            records: records,
            period: period,
            reference: try #require(day.date(calendar: calendar))
        )
        #expect(presentation.bars[0].measurement == .exact(3.5))
        #expect(presentation.bars[0].plannedPercentage == 4)
        #expect(presentation.bars[0].isOverPlan == false)
        #expect(presentation.bars[0].usedOfPlan != nil)
    }

    @Test func zeroPlannedShareIsTreatedAsMissing() throws {
        let day = try LocalDate(year: 2024, month: 6, day: 10)
        let dayDate = try #require(day.date(calendar: calendar))
        let period = try QuotaPeriod(
            start: dayDate,
            end: try #require(calendar.date(byAdding: .day, value: 2, to: dayDate))
        )
        let presentation = present(
            records: [
                DailyUsageRecord(
                    quotaID: UUID(), bucketID: "m", accountLabel: "a",
                    date: day, measurement: .exact(1.27), plannedPercentage: 0
                ),
            ],
            period: period,
            reference: dayDate
        )
        #expect(presentation.bars[0].plannedPercentage == nil)
        #expect(presentation.bars[0].usedOfPlan == nil)
    }

    @Test func livePlanFillsPlannedShareWhenRollupHasNone() throws {
        let day = try LocalDate(year: 2024, month: 6, day: 10)
        let dayDate = try #require(day.date(calendar: calendar))
        let period = try QuotaPeriod(
            start: dayDate,
            end: try #require(calendar.date(byAdding: .day, value: 2, to: dayDate))
        )
        let plan = try AllocationPlan(
            quotaID: UUID(),
            generatedAt: dayDate,
            totalRemaining: 100,
            period: period,
            allocations: [Allocation(date: day, percentage: 5)],
            validation: .exact
        )
        let presentation = present(
            records: [
                DailyUsageRecord(
                    quotaID: plan.quotaID, bucketID: "m", accountLabel: "a",
                    date: day, measurement: .exact(7)
                ),
            ],
            period: period,
            plan: plan,
            reference: dayDate
        )
        #expect(presentation.bars[0].plannedPercentage == 5)
        #expect(presentation.bars[0].isOverPlan)
    }

    private func present(
        records: [DailyUsageRecord],
        period: QuotaPeriod,
        plan: AllocationPlan? = nil,
        reference: Date
    ) -> UsageHistoryPresentation {
        UsageHistoryPresenter.present(
            UsageHistoryPresenter.Source(
                records: records,
                timeline: nil,
                bucketID: "m",
                period: period,
                plan: plan
            ),
            reference: reference,
            calendar: calendar
        )
    }
}
