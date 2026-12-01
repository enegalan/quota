import Foundation

/// Defaults and bounds for what the application tells the user.
///
/// Named here rather than defaulted at each call site, so "what fires when the
/// user has not answered yet" is one decision, and a threshold written as a
/// literal beside a different one would be a second answer to the same question.
public enum NotificationConstants {
    /// Share of today's planned allocation left below which the day is nearly
    /// spent. A tenth: a day planned at 12% warns at 1.2% remaining, and a day
    /// planned at 4% warns at 0.4%. Absolute percents would treat those days as
    /// the same.
    public static let defaultDailyShareThreshold: Double = 0.1

    /// Inclusive lower bound of a daily-share threshold the user may choose.
    public static let minimumDailyShareThreshold: Double = 0.01

    /// Inclusive upper bound of a daily-share threshold the user may choose.
    public static let maximumDailyShareThreshold: Double = 0.5

    /// Hour of day (0…23) when quiet hours begin, in the user's calendar.
    public static let defaultQuietHoursStartHour: Int = 22

    /// Hour of day (0…23) when quiet hours end, in the user's calendar.
    public static let defaultQuietHoursEndHour: Int = 8
}
