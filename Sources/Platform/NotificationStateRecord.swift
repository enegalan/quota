import Core
import Foundation

/// What the application has already told the user about one quota.
///
/// A fact about announcements, not about the quota: it survives a quota being
/// deleted and recreated, and it is written only after a delivery succeeds so a
/// refused delivery leaves the condition unannounced.
public struct NotificationStateRecord: Codable, Sendable, Equatable, Identifiable {
    public let quotaID: UUID

    /// Condition last announced per kind, keyed by `NotificationKind.rawValue`.
    public let announced: [String: AnnouncedCondition]

    public var id: UUID {
        quotaID
    }

    public init(quotaID: UUID, announced: [String: AnnouncedCondition] = [:]) {
        self.quotaID = quotaID
        self.announced = announced
    }

    /// Remembers one kind's condition after a successful delivery.
    public func announcing(_ kind: NotificationKind, condition: String, at date: Date) -> NotificationStateRecord {
        var next = announced
        next[kind.rawValue] = AnnouncedCondition(condition: condition, announcedAt: date)
        return NotificationStateRecord(quotaID: quotaID, announced: next)
    }

    /// Clears one kind when the condition no longer holds, so it can fire again.
    public func clearing(_ kind: NotificationKind) -> NotificationStateRecord {
        var next = announced
        next.removeValue(forKey: kind.rawValue)
        return NotificationStateRecord(quotaID: quotaID, announced: next)
    }
}

/// One announced condition and when it was delivered.
public struct AnnouncedCondition: Codable, Sendable, Equatable {
    public let condition: String
    public let announcedAt: Date

    public init(condition: String, announcedAt: Date) {
        self.condition = condition
        self.announcedAt = announcedAt
    }
}

/// Typed access to remembered notification announcements.
public struct NotificationStateRepository: Sendable {
    private let store: any QuotaStore

    public init(store: any QuotaStore) {
        self.store = store
    }

    /// Every remembered announcement.
    public func all() async throws -> [NotificationStateRecord] {
        try await store.loadNotificationStates()
    }

    /// Flat map of announcement keys to condition strings for the policy.
    public func alreadyAnnounced() async throws -> [String: String] {
        var map: [String: String] = [:]
        for record in try await all() {
            for (kindRaw, announced) in record.announced {
                guard let kind = NotificationKind(rawValue: kindRaw) else { continue }
                let key = NotificationPolicy.announcementKey(quotaID: record.quotaID, kind: kind)
                map[key] = announced.condition
            }
        }
        return map
    }

    /// Records successful deliveries and clears kinds whose condition no longer holds.
    ///
    /// `unverifiable` names quotas whose reading could not back a usage claim
    /// (stale or missing). Their usage-claim state — `limitReached` and
    /// `dailyShareNearlySpent` — is kept: a claim's absence from `holding` says
    /// nothing about whether it still holds.
    ///
    /// The whole read-modify-write runs behind one gate, so two overlapping
    /// evaluations cannot read the same state and overwrite each other.
    public func record(
        delivered: [NotificationEvent],
        holding: [NotificationEvent],
        unverifiable: Set<UUID> = [],
        at date: Date
    ) async throws {
        try await Self.gate.run {
            try await recordUnserialized(
                delivered: delivered,
                holding: holding,
                unverifiable: unverifiable,
                at: date
            )
        }
    }

    private static let gate = SerialGate()

    /// Kinds that need a fresh reading to be claimed at all.
    private static let usageClaimKinds: Set<NotificationKind> = [.limitReached, .dailyShareNearlySpent]

    private func recordUnserialized(
        delivered: [NotificationEvent],
        holding: [NotificationEvent],
        unverifiable: Set<UUID>,
        at date: Date
    ) async throws {
        var byQuota = await Dictionary(uniqueKeysWithValues: try all().map { ($0.quotaID, $0) })
        let holdingByKey = Dictionary(
            uniqueKeysWithValues: holding.map {
                (NotificationPolicy.announcementKey(quotaID: $0.quotaID, kind: $0.kind), $0)
            }
        )

        for event in delivered {
            var record = byQuota[event.quotaID] ?? NotificationStateRecord(quotaID: event.quotaID)
            record = record.announcing(event.kind, condition: event.condition, at: date)
            byQuota[event.quotaID] = record
        }

        // Drop remembered conditions that no longer hold so they can fire again.
        for quotaID in Array(byQuota.keys) {
            guard var record = byQuota[quotaID] else { continue }
            for kind in NotificationKind.allCases {
                let key = NotificationPolicy.announcementKey(quotaID: quotaID, kind: kind)
                guard record.announced[kind.rawValue] != nil else { continue }
                if holdingByKey[key] == nil {
                    if Self.usageClaimKinds.contains(kind), unverifiable.contains(quotaID) {
                        continue
                    }
                    record = record.clearing(kind)
                } else if let holding = holdingByKey[key],
                          record.announced[kind.rawValue]?.condition != holding.condition
                {
                    record = record.clearing(kind)
                }
            }
            byQuota[quotaID] = record
        }

        try await store.saveNotificationStates(Array(byQuota.values))
    }
}

/// Runs async operations one at a time, in the order they were submitted.
///
/// An actor alone is not enough: it is reentrant across `await`, so two
/// read-modify-writes could still interleave. Each operation waits for the one
/// before it to finish.
private actor SerialGate {
    private var tail: Task<Void, Never>?

    func run(_ operation: @escaping @Sendable () async throws -> Void) async throws {
        let previous = tail
        let task = Task {
            await previous?.value
            try await operation()
        }
        tail = Task { _ = try? await task.value }
        try await task.value
    }
}
