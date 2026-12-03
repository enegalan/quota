import Foundation
import Testing
@testable import Core

@Suite("DailyUsage")
struct DailyUsageTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    @Test func dayWithBaselineIsExact() throws {
        let day = date(2024, 6, 10)
        let timeline = try UsageTimeline(points: [
            TimelinePoint(recordedAt: date(2024, 6, 9, 20), bucketID: "m", usagePercentage: 10),
            TimelinePoint(recordedAt: date(2024, 6, 10, 18), bucketID: "m", usagePercentage: 16),
        ])
        let measurement = timeline.measurement(
            bucketID: "m",
            day: day,
            reference: date(2024, 6, 10, 23),
            calendar: calendar
        )
        #expect(measurement == .exact(6))
    }

    @Test func dayWithoutBaselineIsFloor() throws {
        let day = date(2024, 6, 10)
        let timeline = try UsageTimeline(points: [
            TimelinePoint(recordedAt: date(2024, 6, 10, 9), bucketID: "m", usagePercentage: 10),
            TimelinePoint(recordedAt: date(2024, 6, 10, 18), bucketID: "m", usagePercentage: 14),
        ])
        let measurement = timeline.measurement(
            bucketID: "m",
            day: day,
            reference: date(2024, 6, 10, 23),
            calendar: calendar
        )
        #expect(measurement == .floor(4))
    }

    @Test func dayWithNoReadingIsUnknown() throws {
        let day = date(2024, 6, 10)
        let timeline = try UsageTimeline(points: [
            TimelinePoint(recordedAt: date(2024, 6, 8, 12), bucketID: "m", usagePercentage: 5),
        ])
        let measurement = timeline.measurement(
            bucketID: "m",
            day: day,
            reference: date(2024, 6, 11),
            calendar: calendar
        )
        #expect(measurement == .unknown)
    }

    @Test func futureDayIsNotYet() {
        let timeline = UsageTimeline(points: [])
        let measurement = timeline.measurement(
            bucketID: "m",
            day: date(2024, 6, 12),
            reference: date(2024, 6, 10),
            calendar: calendar
        )
        #expect(measurement == .notYet)
    }

    private func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int = 0
    ) -> Date {
        calendar.date(from: DateComponents(
            year: year, month: month, day: day, hour: hour
        )) ?? Date(timeIntervalSince1970: 0)
    }
}
