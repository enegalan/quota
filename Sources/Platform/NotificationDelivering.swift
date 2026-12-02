import Core
import Foundation
@preconcurrency import UserNotifications

/// How a notification leaves the application.
///
/// Delivery is a seam: the policy decides what to say, and an implementation
/// decides how. A build without a working system channel is the same build with
/// a different implementation of this protocol.
public protocol NotificationDelivering: Sendable {
    /// Whether the system will accept a notification from this build.
    var isAvailable: Bool { get async }

    /// Delivers the events. Returns those that were accepted, so remembered
    /// state is only written for what was really sent.
    func deliver(_ events: [NotificationEvent]) async -> [NotificationEvent]
}

/// Records what it was given, for tests and for builds with no system channel.
public actor RecordingNotificationDeliverer: NotificationDelivering {
    public private(set) var delivered: [NotificationEvent] = []
    public var isAvailableValue: Bool

    public init(isAvailable: Bool = true) {
        isAvailableValue = isAvailable
    }

    public var isAvailable: Bool {
        get async { isAvailableValue }
    }

    public func deliver(_ events: [NotificationEvent]) async -> [NotificationEvent] {
        guard isAvailableValue else { return [] }
        delivered.append(contentsOf: events)
        return events
    }
}

/// Delivers through Notification Centre when the user has granted permission.
public final class SystemNotificationDeliverer: NotificationDelivering, @unchecked Sendable {
    public init() {}

    public var isAvailable: Bool {
        get async {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                return true
            default:
                return false
            }
        }
    }

    /// Asks for permission. Call only when the user turns the channel on.
    public func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    public func deliver(_ events: [NotificationEvent]) async -> [NotificationEvent] {
        guard await isAvailable else { return [] }
        var accepted: [NotificationEvent] = []
        let center = UNUserNotificationCenter.current()
        for event in events where event.kind != .readingIsStale {
            let content = UNMutableNotificationContent()
            content.title = event.title
            content.body = event.body
            content.sound = .default
            // Groups alerts from one integration in Notification Centre.
            content.threadIdentifier = event.providerID
            let request = UNNotificationRequest(
                identifier: event.id,
                content: content,
                trigger: nil
            )
            do {
                try await center.add(request)
                accepted.append(event)
            } catch {
                continue
            }
        }
        return accepted
    }
}
