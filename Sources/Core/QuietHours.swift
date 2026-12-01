import Foundation

/// Hours in the user's calendar during which the application does not interrupt.
///
/// Stored as two hour-of-day values rather than as wall-clock instants, so the
/// window follows the user across time zones and daylight-saving transitions the
/// same way every other date figure does — through a `Calendar` the caller
/// supplies.
public struct QuietHours: Sendable, Equatable, Codable, Hashable {
    /// Hour of day (0…23) when quiet hours begin, inclusive.
    public let startHour: Int

    /// Hour of day (0…23) when quiet hours end, exclusive.
    public let endHour: Int

    /// - Throws: `QuotaDomainError.invalidIdentifier` when either hour is outside 0…23.
    public init(startHour: Int, endHour: Int) throws {
        guard (0 ... 23).contains(startHour), (0 ... 23).contains(endHour) else {
            throw QuotaDomainError.invalidIdentifier("quietHours")
        }
        self.startHour = startHour
        self.endHour = endHour
    }

    /// The project's default quiet window: 22:00 until 08:00.
    public static let `default`: QuietHours = // Defaults are constants; construction cannot fail for them.
        // swiftlint:disable:next force_try
        try! QuietHours(
            startHour: NotificationConstants.defaultQuietHoursStartHour,
            endHour: NotificationConstants.defaultQuietHoursEndHour
        )

    /// Whether `date` falls inside the quiet window in `calendar`.
    ///
    /// A window that wraps midnight (start > end) covers the evening of one day
    /// and the morning of the next. A window that does not wrap covers a single
    /// contiguous block. Equal start and end means the whole day is quiet.
    public func contains(_ date: Date, calendar: Calendar) -> Bool {
        let hour = calendar.component(.hour, from: date)
        if startHour == endHour {
            return true
        }
        if startHour < endHour {
            return hour >= startHour && hour < endHour
        }
        return hour >= startHour || hour < endHour
    }
}
