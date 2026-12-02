import Foundation

/// What kind of condition the application may tell the user about.
///
/// Four kinds, and no others. Each one is a fact the user can act on or must
/// know about a figure on screen; everything else is a dashboard fact and stays
/// in the popover.
public enum NotificationKind: String, Sendable, Codable, CaseIterable, Hashable {
    /// A pool's usage has reached 100%.
    case limitReached

    /// The provider needs the user to sign in again.
    case providerNeedsAction

    /// What is left of today's share has fallen below the user's threshold.
    case dailyShareNearlySpent

    /// No successful reading for longer than the staleness line.
    case readingIsStale
}

/// What the policy needs to know about a provider, in the policy's own terms.
///
/// Mapped from the platform's connection state by the caller, because the error
/// vocabulary belongs to the plugin contract and the core may not know it.
public struct ProviderCondition: Sendable, Equatable, Hashable {
    /// Whether the provider is asking the user to do something.
    public enum Need: String, Sendable, Equatable, Hashable {
        case none
        case authenticationRequired
        case authenticationExpired
    }

    public let quotaID: UUID
    public let providerID: String
    public let need: Need

    /// Whether the user has switched this provider off.
    public let isEnabled: Bool

    public init(quotaID: UUID, providerID: String, need: Need, isEnabled: Bool) {
        self.quotaID = quotaID
        self.providerID = providerID
        self.need = need
        self.isEnabled = isEnabled
    }
}

/// The user's choices about being told things.
public struct NotificationSettings: Sendable, Equatable, Hashable, Codable {
    /// Kinds the user wants to hear about.
    public var enabledKinds: Set<NotificationKind>

    /// Share of today's planned allocation left below which the day is nearly
    /// spent. A fraction of the day's plan, not an absolute figure.
    public var dailyShareThreshold: Double

    /// Hours during which nothing interrupts, except `limitReached`.
    public var quietHours: QuietHours

    public init(
        enabledKinds: Set<NotificationKind> = NotificationSettings.defaultEnabledKinds,
        dailyShareThreshold: Double = NotificationConstants.defaultDailyShareThreshold,
        quietHours: QuietHours = .default
    ) {
        self.enabledKinds = enabledKinds
        self.dailyShareThreshold = dailyShareThreshold
        self.quietHours = quietHours
    }

    /// Kinds that fire without the user asking: the ones that are rare and
    /// actionable. The day-nearly-spent and stale-reading kinds stay off until
    /// the user turns them on.
    public static let defaultEnabledKinds: Set<NotificationKind> = [
        .limitReached,
        .providerNeedsAction,
    ]

    /// Settings used when the user has never chosen.
    public static let `default` = NotificationSettings()

    /// Older documents omit newer keys; fill them from the defaults.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawKinds = try container.decodeIfPresent([String].self, forKey: .enabledKinds)
        if let rawKinds {
            enabledKinds = Set(rawKinds.compactMap(NotificationKind.init(rawValue:)))
        } else {
            enabledKinds = Self.defaultEnabledKinds
        }
        dailyShareThreshold = try container.decodeIfPresent(Double.self, forKey: .dailyShareThreshold)
            ?? NotificationConstants.defaultDailyShareThreshold
        quietHours = try container.decodeIfPresent(QuietHours.self, forKey: .quietHours) ?? .default
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(enabledKinds.map(\.rawValue).sorted(), forKey: .enabledKinds)
        try container.encode(dailyShareThreshold, forKey: .dailyShareThreshold)
        try container.encode(quietHours, forKey: .quietHours)
    }

    private enum CodingKeys: String, CodingKey {
        case enabledKinds
        case dailyShareThreshold
        case quietHours
    }
}

/// One thing the application has decided to say.
public struct NotificationEvent: Sendable, Equatable, Hashable, Identifiable {
    public let kind: NotificationKind
    public let quotaID: UUID
    /// The integration the quota belongs to, so alerts from one integration
    /// can be grouped together.
    public let providerID: String
    public let title: String
    public let body: String

    /// Stable identity of the condition, so the same condition is not announced
    /// twice while it still holds.
    public let condition: String

    public var id: String {
        "\(quotaID.uuidString).\(kind.rawValue).\(condition)"
    }

    public init(
        kind: NotificationKind,
        quotaID: UUID,
        providerID: String,
        title: String,
        body: String,
        condition: String
    ) {
        self.kind = kind
        self.quotaID = quotaID
        self.providerID = providerID
        self.title = title
        self.body = body
        self.condition = condition
    }
}
