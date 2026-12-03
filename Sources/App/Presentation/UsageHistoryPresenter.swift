import Core
import Foundation
import Platform

/// What the USAGE section draws for one quota.
struct UsageHistoryPresentation: Sendable, Equatable {
    /// Days with a measurement, oldest first. Empty days are omitted.
    let bars: [UsageHistoryBar]
    let averagePercentage: Double?
    /// Whether the average includes a floor day, so it is a lower bound.
    var averageIsLowerBound = false
    let measuredDayCount: Int
    /// Days in the period before watching started, or with no usable reading.
    let unmeasuredDayCount: Int
    let watchingSince: LocalDate?
    let scaleMaximum: Double

    struct UsageHistoryBar: Sendable, Equatable, Identifiable {
        let date: LocalDate
        let measurement: DailyMeasurement
        let plannedPercentage: Double?
        var id: LocalDate {
            date
        }

        var used: Double {
            measurement.amount ?? 0
        }

        var isFloor: Bool {
            if case .floor = measurement {
                return true
            }
            return false
        }

        /// Share of the day's plan that was used, when a plan exists.
        var usedOfPlan: Double? {
            guard let planned = plannedPercentage, planned > UsageConstants.minimumPercentage else {
                return nil
            }
            return used / planned
        }

        var isOverPlan: Bool {
            guard let planned = plannedPercentage else { return false }
            return used > planned + UsageConstants.percentageRoundingTolerance
        }
    }
}

/// Builds the usage-history section from rollups and, when needed, the timeline.
enum UsageHistoryPresenter {
    /// Everything needed to draw one quota's history at a reference instant.
    struct Source: Sendable {
        let records: [DailyUsageRecord]
        let timeline: UsageTimeline?
        let bucketID: String?
        let period: QuotaPeriod
        let plan: AllocationPlan?
    }

    static func present(
        _ source: Source,
        reference: Date,
        calendar: Calendar
    ) -> UsageHistoryPresentation {
        let today = LocalDate(date: reference, calendar: calendar)
        let periodStart = LocalDate(date: source.period.start, calendar: calendar)
        let end = min(today, LocalDate(date: source.period.end, calendar: calendar))
        let watching = source.timeline?.points.first.map {
            LocalDate(date: $0.recordedAt, calendar: calendar)
        }
        guard periodStart <= end else {
            return empty(watchingSince: watching)
        }

        let all = bars(
            range: (periodStart, end),
            today: today,
            source: source,
            clock: (reference, calendar)
        )
        let measuredBars = all.filter(\.measurement.isMeasured)
        let measured = measuredBars.map(\.used)
        let average = measured.isEmpty
            ? nil
            : measured.reduce(0, +) / Double(measured.count)
        let plannedValues = measuredBars.compactMap(\.plannedPercentage)
        let scale = (measured + plannedValues).max() ?? UsageConstants.percentageScale

        return UsageHistoryPresentation(
            bars: measuredBars,
            averagePercentage: average,
            averageIsLowerBound: measuredBars.contains(where: \.isFloor),
            measuredDayCount: measuredBars.count,
            unmeasuredDayCount: all.count - measuredBars.count,
            watchingSince: watching,
            scaleMaximum: max(scale, UsageConstants.percentageRoundingTolerance)
        )
    }

    private static func empty(watchingSince: LocalDate?) -> UsageHistoryPresentation {
        UsageHistoryPresentation(
            bars: [],
            averagePercentage: nil,
            measuredDayCount: 0,
            unmeasuredDayCount: 0,
            watchingSince: watchingSince,
            scaleMaximum: UsageConstants.percentageScale
        )
    }

    private static func bars(
        range: (LocalDate, LocalDate),
        today: LocalDate,
        source: Source,
        clock: (Date, Calendar)
    ) -> [UsageHistoryPresentation.UsageHistoryBar] {
        let (periodStart, end) = range
        let (reference, calendar) = clock
        let byDate = Dictionary(uniqueKeysWithValues: source.records.map { ($0.date, $0) })
        var all: [UsageHistoryPresentation.UsageHistoryBar] = []
        var cursor = periodStart
        while cursor <= end {
            let record = byDate[cursor]
            let measurement = resolvedMeasurement(
                record: record,
                today: today,
                source: source,
                date: cursor,
                clock: clock
            )
            let rawPlanned = record?.plannedPercentage ?? source.plan?.allocation(on: cursor)?.percentage
            // A zero share is not a day's quota worth comparing against.
            let planned = (rawPlanned ?? 0) > UsageConstants.minimumPercentage ? rawPlanned : nil
            all.append(
                UsageHistoryPresentation.UsageHistoryBar(
                    date: cursor,
                    measurement: measurement,
                    plannedPercentage: planned
                )
            )
            guard let dayStart = cursor.date(calendar: calendar),
                  let next = calendar.date(byAdding: .day, value: 1, to: dayStart)
            else { break }
            cursor = LocalDate(date: next, calendar: calendar)
        }
        return all
    }

    private static func resolvedMeasurement(
        record: DailyUsageRecord?,
        today: LocalDate,
        source: Source,
        date: LocalDate,
        clock: (Date, Calendar)
    ) -> DailyMeasurement {
        if let record, record.measurement.isMeasured || record.date < today {
            if record.measurement == .notYet {
                return fallbackMeasurement(source: source, date: date, clock: clock)
            }
            return record.measurement
        }
        if date == today || record == nil {
            return fallbackMeasurement(source: source, date: date, clock: clock)
        }
        return record?.measurement
            ?? fallbackMeasurement(source: source, date: date, clock: clock)
    }

    private static func fallbackMeasurement(
        source: Source,
        date: LocalDate,
        clock: (Date, Calendar)
    ) -> DailyMeasurement {
        let (reference, calendar) = clock
        guard let timeline = source.timeline,
              let bucketID = source.bucketID,
              let day = date.date(calendar: calendar)
        else {
            return .unknown
        }
        return timeline.measurement(
            bucketID: bucketID,
            day: day,
            reference: reference,
            calendar: calendar
        )
    }
}
