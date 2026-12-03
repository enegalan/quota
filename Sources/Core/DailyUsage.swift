import Foundation

/// What the application measured of one day, distinguishing absence from zero.
///
/// A number alone cannot say whether it is a measurement, a floor, or an
/// absence. The history view and the calendar both need all four answers, and
/// they must come from one rule.
public enum DailyMeasurement: Sendable, Equatable, Hashable, Codable {
    /// Measured against a reading from before the day: the day's exact use.
    case exact(Double)

    /// Measured from the day's first reading, because the meter started or
    /// reset during the day. A floor: at least this much was used.
    case floor(Double)

    /// The day has not begun.
    case notYet

    /// The day cannot be measured: there is no usable reading in it.
    case unknown

    /// The measured amount when one exists, otherwise nil.
    public var amount: Double? {
        switch self {
        case .exact(let value), .floor(let value):
            value
        case .notYet, .unknown:
            nil
        }
    }

    /// Whether this day contributes to an average of measured days.
    public var isMeasured: Bool {
        switch self {
        case .exact, .floor:
            true
        case .notYet, .unknown:
            false
        }
    }
}

/// One day's measured use for one pool.
public struct DailyUsage: Sendable, Equatable, Identifiable, Hashable {
    public let date: LocalDate
    public let measurement: DailyMeasurement

    public var id: LocalDate {
        date
    }

    public init(date: LocalDate, measurement: DailyMeasurement) {
        self.date = date
        self.measurement = measurement
    }
}

public extension UsageTimeline {
    /// Every day from `from` through `to` with what was used on it.
    ///
    /// Uses the same rule as `usedDuring`, so the history view and the calendar
    /// cannot disagree about a day. Keeps exact, floor, not-yet, and unknown
    /// apart rather than collapsing them into an optional Double.
    func dailyUsage(
        bucketID: String,
        from start: LocalDate,
        to end: LocalDate,
        reference: Date,
        calendar: Calendar
    ) -> [DailyUsage] {
        var days: [DailyUsage] = []
        var cursor = start
        while cursor <= end {
            guard let dayStart = cursor.date(calendar: calendar) else { break }
            let measurement = measurement(
                bucketID: bucketID,
                day: dayStart,
                reference: reference,
                calendar: calendar
            )
            days.append(DailyUsage(date: cursor, measurement: measurement))
            guard let next = calendar.date(byAdding: .day, value: 1, to: dayStart) else { break }
            cursor = LocalDate(date: next, calendar: calendar)
        }
        return days
    }

    /// Classifies one day under the four answers of `DailyMeasurement`.
    func measurement(
        bucketID: String,
        day: Date,
        reference: Date,
        calendar: Calendar
    ) -> DailyMeasurement {
        let start = calendar.startOfDay(for: day)
        guard start <= reference else { return .notYet }
        let end = min(dayEnd(start, calendar: calendar), reference)

        if let exact = usedOn(bucketID: bucketID, from: start, to: end, calendar: calendar) {
            return .exact(exact)
        }
        if let floor = usedSinceFirstReadingOn(
            bucketID: bucketID,
            onOrAfter: start,
            to: end,
            calendar: calendar
        ) {
            return .floor(floor.used)
        }
        // A past or current day with no usable reading is unknown, never zero.
        return .unknown
    }

    private func dayEnd(_ start: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: 1, to: start) ?? start
    }
}
