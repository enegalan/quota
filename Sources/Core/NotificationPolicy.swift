import Foundation

/// Pure policy that decides what the application should say.
///
/// Takes values and an instant; touches no framework and no I/O. Every branch —
/// a limit reached, a nearly spent day, a provider asking for attention, a
/// condition already announced — is a test with no running application and no
/// notification centre. Quiet time is left to the system's Focus modes.
public enum NotificationPolicy {
    /// Inputs shared by visible and deliverable evaluation.
    public struct Request: Sendable {
        public let summaries: [QuotaSummary]
        public let conditions: [ProviderCondition]
        public let settings: NotificationSettings
        public let alreadyAnnounced: [String: String]
        public let now: Date
        public let calendar: Calendar

        public init(
            summaries: [QuotaSummary],
            conditions: [ProviderCondition],
            settings: NotificationSettings,
            alreadyAnnounced: [String: String] = [:],
            now: Date,
            calendar: Calendar
        ) {
            self.summaries = summaries
            self.conditions = conditions
            self.settings = settings
            self.alreadyAnnounced = alreadyAnnounced
            self.now = now
            self.calendar = calendar
        }
    }

    /// Conditions that hold right now, without regard to what has already been
    /// announced.
    ///
    /// Not shown anywhere: the announcement record uses it to forget a condition
    /// once it clears, so the same condition can notify again when it returns.
    public static func holding(_ request: Request) -> [NotificationEvent] {
        evaluate(request, forDelivery: false)
    }

    /// Events that should be delivered now.
    ///
    /// Skips conditions already announced while they still hold, and never
    /// makes a usage claim from a stale reading.
    public static func events(_ request: Request) -> [NotificationEvent] {
        evaluate(request, forDelivery: true)
    }

    /// Quotas whose usage claims were withheld because the reading cannot back
    /// them: out of date, or not there at all.
    ///
    /// A usage condition missing from `visible` for one of these is unknown,
    /// not resolved, so what was announced about it must be kept.
    public static func unverifiableQuotaIDs(_ request: Request) -> Set<UUID> {
        Set(
            request.summaries
                .filter { $0.snapshot == nil || $0.isOutOfDate(asOf: request.now) }
                .map(\.quota.id)
        )
    }

    /// Key under which a condition is remembered for one quota and kind.
    public static func announcementKey(quotaID: UUID, kind: NotificationKind) -> String {
        "\(quotaID.uuidString).\(kind.rawValue)"
    }

    // MARK: - Evaluation

    private static func evaluate(_ request: Request, forDelivery: Bool) -> [NotificationEvent] {
        let byQuota = Dictionary(uniqueKeysWithValues: request.conditions.map { ($0.quotaID, $0) })
        var events: [NotificationEvent] = []
        for summary in request.summaries {
            let condition = byQuota[summary.quota.id] ?? ProviderCondition(
                quotaID: summary.quota.id,
                providerID: summary.quota.providerID.rawValue,
                need: .none,
                isEnabled: true
            )
            guard condition.isEnabled else { continue }
            let candidates = candidates(
                for: summary,
                condition: condition,
                settings: request.settings,
                now: request.now,
                calendar: request.calendar
            )
            for event in candidates {
                if forDelivery {
                    guard shouldDeliver(event, request: request) else { continue }
                }
                events.append(event)
            }
        }
        return events
    }

    private static func shouldDeliver(
        _ event: NotificationEvent,
        request: Request
    ) -> Bool {
        let key = announcementKey(quotaID: event.quotaID, kind: event.kind)
        if request.alreadyAnnounced[key] == event.condition {
            return false
        }
        return true
    }

    private static func candidates(
        for summary: QuotaSummary,
        condition: ProviderCondition,
        settings: NotificationSettings,
        now: Date,
        calendar: Calendar
    ) -> [NotificationEvent] {
        var events: [NotificationEvent] = []
        let name = summary.quota.name
        let outOfDate = summary.isOutOfDate(asOf: now)

        if settings.enabledKinds.contains(.providerNeedsAction),
           let auth = authEvent(condition: condition, name: name, summary: summary, now: now)
        {
            events.append(auth)
        }

        // Usage claims require a fresh reading. A stale figure is not a claim.
        guard !outOfDate, summary.snapshot != nil else { return events }

        if settings.enabledKinds.contains(.limitReached),
           let limit = limitEvent(summary: summary, name: name, calendar: calendar)
        {
            events.append(limit)
        }

        if settings.enabledKinds.contains(.dailyShareNearlySpent),
           let day = dayEvent(
               summary: summary,
               name: name,
               threshold: settings.dailyShareThreshold,
               today: LocalDate(date: now, calendar: calendar)
           )
        {
            events.append(day)
        }

        return events
    }

    private static func authEvent(
        condition: ProviderCondition,
        name: String,
        summary: QuotaSummary,
        now: Date
    ) -> NotificationEvent? {
        let label: String
        switch condition.need {
        case .none:
            return nil
        case .authenticationRequired:
            label = "required"
        case .authenticationExpired:
            label = "expired"
        }
        let age = summary.snapshot.map { StalenessPolicy.age(of: $0, now: now) }
        let ageText = age.map(describeAge) ?? "an earlier reading"
        return NotificationEvent(
            kind: .providerNeedsAction,
            quotaID: condition.quotaID,
            providerID: condition.providerID,
            title: name,
            body: "\(name) needs to be signed in again. The figures shown are from \(ageText).",
            condition: "auth:\(label)"
        )
    }

    private static func limitEvent(
        summary: QuotaSummary,
        name: String,
        calendar: Calendar
    ) -> NotificationEvent? {
        guard let bucket = summary.usage,
              bucket.usagePercentage >= UsageConstants.maximumPercentage else { return nil }
        let pool = bucket.displayName
        let reset = LocalDate(date: bucket.period.end, calendar: calendar)
        return NotificationEvent(
            kind: .limitReached,
            quotaID: summary.quota.id,
            providerID: summary.quota.providerID.rawValue,
            title: "\(name) · \(pool)",
            body: "The allowance for \(pool) is used up. It resets on \(reset.description).",
            // The period's reset instant is part of the condition, so a limit
            // exhausted again after a reset is a new condition, while repeated
            // readings within one period keep the same one.
            condition: "limit:\(bucket.id):\(Int(bucket.period.end.timeIntervalSince1970))"
        )
    }

    private static func dayEvent(
        summary: QuotaSummary,
        name: String,
        threshold: Double,
        today: LocalDate
    ) -> NotificationEvent? {
        // An allowance built for another day — the load began before midnight
        // and the decision came after — is not a claim about today.
        guard let allowance = summary.todayAllowance,
              allowance.date == today,
              allowance.suggested > UsageConstants.minimumPercentage,
              let remaining = allowance.remainingAfterToday,
              allowance.usedToday != nil else { return nil }
        let floor = allowance.suggested * threshold
        guard remaining <= floor else { return nil }
        let remainingText = format(remaining)
        let plannedText = format(allowance.suggested)
        return NotificationEvent(
            kind: .dailyShareNearlySpent,
            quotaID: summary.quota.id,
            providerID: summary.quota.providerID.rawValue,
            title: name,
            body: "\(remainingText)% of today's \(plannedText)% is left.",
            condition: "day:\(allowance.date.description)"
        )
    }

    private static func describeAge(_ age: TimeInterval) -> String {
        let minutes = Int(age / 60)
        if minutes < 60 {
            return "\(max(minutes, 1)) minutes ago"
        }
        let hours = minutes / 60
        if hours == 1 {
            return "1 hour ago"
        }
        return "\(hours) hours ago"
    }

    private static func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }
}
