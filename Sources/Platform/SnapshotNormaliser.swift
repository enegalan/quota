import Core
import Foundation
import PluginKit

/// Turns a plugin's answer into the app's own reading.
///
/// The boundary where a provider's vocabulary becomes the app's: dates as
/// strings become dates, percentages become buckets, and one provider's set of
/// quotas becomes one snapshot. Isolated here because this is where a provider
/// can be wrong in a way the rest of the app must not inherit — an unparseable
/// date, a percentage over 100, a period that runs backwards — and each of those
/// wants to become a failure the user can be told about rather than a value that
/// quietly propagates.
public enum SnapshotNormaliser: Sendable {
    /// Converts one provider's answer into a snapshot.
    ///
    /// - Throws: `NormalisationError` with a reason, which the caller turns into
    ///   a `SyncFailure` — never into a partially built snapshot.
    public static func snapshot(
        from result: UsageResult,
        recordedAt: Date,
        limits: [ProviderLimit] = []
    ) throws -> UsageSnapshot {
        // Checked before the buckets are built, because an answer with no quotas
        // has no dates to read and reporting "unreadable period" for it would send
        // a provider author looking at their date format.
        guard !result.quotas.isEmpty else { throw NormalisationError.noBuckets }
        var buckets: [UsageBucket] = []
        for usage in result.quotas {
            guard let percentage = validPercentage(usage.usagePercentage) else {
                throw NormalisationError.usageOutOfRange(usage.externalID, usage.usagePercentage)
            }
            // Read from every quota rather than the first: two limits on one
            // account need not share a clock, and taking the first window for all
            // of them is how a five-hour limit becomes a week-long plan.
            buckets.append(
                try UsageBucket(
                    id: usage.bucketID,
                    displayName: usage.bucketDisplayName,
                    usagePercentage: percentage,
                    period: try period(of: usage)
                )
            )
        }
        return try UsageSnapshot(
            updatedAt: recordedAt,
            buckets: buckets,
            knownLimits: limits.map { limit in
                KnownLimit(
                    id: limit.id,
                    name: limit.name,
                    menuBarLabel: limit.menuBarLabel,
                    shownWhenUnavailable: limit.shownWhenUnavailable
                )
            },
            resetCredits: result.resetCredits?.map { credit in
                ResetCredit(id: credit.id, title: credit.title, expiresAt: credit.expiresAt.flatMap(date))
            }
        )
    }

    /// The window one of the provider's limits is measured over.
    ///
    /// Taken from the provider rather than the quota, which is the whole reason
    /// exists: a provider that rolls its period over says so, and the
    /// app has to believe it or used-today becomes a total across two cycles.
    private static func period(of usage: ProviderUsage) throws -> QuotaPeriod {
        guard let start = date(usage.periodStart), let end = date(usage.periodEnd) else {
            throw NormalisationError.unreadablePeriod(usage.externalID)
        }
        return try QuotaPeriod(start: start, end: end)
    }

    /// The first instant of a `yyyy-MM-dd` day, or the whole instant an ISO
    /// 8601 timestamp names.
    ///
    /// Both spellings, because providers write both — and the difference is
    /// the fact a reset time is made of. A provider naming 10:46 as its reset
    /// hands the app an instant; parsing only the day would turn it into
    /// midnight and the interface would name an hour the provider never said.
    ///
    /// A day-only boundary is still parsed in UTC on purpose: a period
    /// boundary that arrives as a calendar day is a calendar day in the
    /// provider's terms, and resolving it against the user's timezone would
    /// move a period by a day for anyone west of Greenwich. The formatters are
    /// made per call rather than shared, because `ISO8601DateFormatter` is not
    /// `Sendable` and a shared one would be a data race the next time two
    /// quotas are read at once — which must be possible.
    private static func date(_ text: String) -> Date? {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let instant = fractional.date(from: text) {
            return instant
        }
        let whole = ISO8601DateFormatter()
        whole.formatOptions = [.withInternetDateTime]
        if let instant = whole.date(from: text) {
            return instant
        }
        let day = ISO8601DateFormatter()
        day.formatOptions = [.withFullDate]
        day.timeZone = TimeZone(secondsFromGMT: 0)
        return day.date(from: text)
    }

    /// The percentage, when it is one that can be shown as a figure.
    ///
    /// Checked before the bucket is built so a refusal can name the provider's own
    /// bucket and the exact number it sent, which a validation failure raised
    /// further in could not. Non-finite values are refused here for the same
    /// reason: they satisfy no comparison a range check can make sense of, and a
    /// figure that compares false against every limit is not one to display.
    private static func validPercentage(_ value: Double) -> Double? {
        guard value.isFinite, UsageConstants.percentageRange.contains(value) else { return nil }
        return value
    }
}

public enum NormalisationError: Error, Equatable {
    case noBuckets
    case unreadablePeriod(String)
    case usageOutOfRange(String, Double)

    /// The protocol error code this failure should be recorded as.
    ///
    /// A provider that answers with a number the app cannot use is not
    /// unavailable and not rate limited; it is answering wrongly, and the
    /// interface says so rather than showing a number with a footnote.
    public var code: ProviderErrorCode {
        .invalidResponse
    }
}
