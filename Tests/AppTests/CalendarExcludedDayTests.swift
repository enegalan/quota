import Core
import Foundation
import Testing
@testable import App

@Suite("Calendar excluded days")
struct CalendarExcludedDayTests {
    @Test("An excluded day is marked and planned at zero")
    func excludedDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Madrid") ?? .current
        calendar.firstWeekday = 2
        let start = try #require(try LocalDate(year: 2026, month: 3, day: 1).date(calendar: calendar))
        let end = try #require(try LocalDate(year: 2026, month: 3, day: 31).date(calendar: calendar))
        let plan = try AllocationEngine(calendar: calendar).plan(
            quotaID: UUID(),
            policy: .even,
            period: try QuotaPeriod(start: start, end: end),
            totalRemaining: 100,
            asOf: start
        )
        let excluded = try LocalDate(year: 2026, month: 3, day: 20)
        let presenter = CalendarPresenter(
            plan: plan,
            timeline: nil,
            allowance: nil,
            bucketID: "primary",
            calendar: calendar,
            reference: try #require(try LocalDate(year: 2026, month: 3, day: 15).date(calendar: calendar)),
            excludedDates: [excluded]
        )
        let day = presenter.day(excluded)
        #expect(day.isExcluded)
        #expect(day.planned == 0)
        #expect(day.kind == .future)
    }
}
