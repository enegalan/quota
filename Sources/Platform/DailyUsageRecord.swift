import Core
import Foundation

/// One day's measured use for one quota and pool, kept after the timeline's
/// retention window would have forgotten it.
public struct DailyUsageRecord: Codable, Sendable, Equatable, Identifiable, Hashable {
    public let quotaID: UUID
    public let bucketID: String
    public let accountLabel: String
    public let date: LocalDate
    public let measurement: DailyMeasurement

    /// The share the plan assigned this day at the moment the day began, when
    /// known. Absent for days rolled up before plan capture existed.
    public let plannedPercentage: Double?

    public var id: String {
        "\(quotaID.uuidString).\(bucketID).\(accountLabel).\(date.description)"
    }

    public init(
        quotaID: UUID,
        bucketID: String,
        accountLabel: String,
        date: LocalDate,
        measurement: DailyMeasurement,
        plannedPercentage: Double? = nil
    ) {
        self.quotaID = quotaID
        self.bucketID = bucketID
        self.accountLabel = accountLabel
        self.date = date
        self.measurement = measurement
        self.plannedPercentage = plannedPercentage
    }
}

/// Typed access to permanent daily usage rollups.
public struct DailyUsageRepository: Sendable {
    private let store: any QuotaStore

    public init(store: any QuotaStore) {
        self.store = store
    }

    public func all() async throws -> [DailyUsageRecord] {
        try await store.loadDailyUsage()
    }

    /// Records for one quota and pool, oldest first.
    public func records(
        quotaID: UUID,
        bucketID: String,
        accountLabel: String
    ) async throws -> [DailyUsageRecord] {
        try await all()
            .filter {
                $0.quotaID == quotaID
                    && $0.bucketID == bucketID
                    && $0.accountLabel == accountLabel
            }
            .sorted { $0.date < $1.date }
    }

    /// Whether a day has already been written for this pool.
    public func contains(
        quotaID: UUID,
        bucketID: String,
        accountLabel: String,
        date: LocalDate
    ) async throws -> Bool {
        try await all().contains {
            $0.quotaID == quotaID
                && $0.bucketID == bucketID
                && $0.accountLabel == accountLabel
                && $0.date == date
        }
    }

    /// Finalises completed days. A finished measurement is never rewritten; a
    /// day that only held a planned share (`.notYet`) receives its measurement
    /// once, keeping the planned share that was captured at day start.
    public func finalizeDays(_ records: [DailyUsageRecord]) async throws {
        guard !records.isEmpty else { return }
        var existing = try await all()
        for record in records {
            if let index = existing.firstIndex(where: { $0.id == record.id }) {
                let prior = existing[index]
                if prior.measurement.isMeasured {
                    continue
                }
                existing[index] = DailyUsageRecord(
                    quotaID: prior.quotaID,
                    bucketID: prior.bucketID,
                    accountLabel: prior.accountLabel,
                    date: prior.date,
                    measurement: record.measurement,
                    plannedPercentage: prior.plannedPercentage ?? record.plannedPercentage
                )
            } else {
                existing.append(record)
            }
        }
        try await store.saveDailyUsage(existing)
    }

    /// Remembers the plan's share for a day at the moment the day begins.
    ///
    /// Written once: a later replan does not overwrite the share the day started
    /// with. That share is what "planned versus actual" compares against.
    public func capturePlanned(
        quotaID: UUID,
        bucketID: String,
        accountLabel: String,
        date: LocalDate,
        plannedPercentage: Double
    ) async throws {
        var existing = try await all()
        if let index = existing.firstIndex(where: {
            $0.quotaID == quotaID
                && $0.bucketID == bucketID
                && $0.accountLabel == accountLabel
                && $0.date == date
        }) {
            guard existing[index].plannedPercentage == nil else { return }
            let prior = existing[index]
            existing[index] = DailyUsageRecord(
                quotaID: prior.quotaID,
                bucketID: prior.bucketID,
                accountLabel: prior.accountLabel,
                date: prior.date,
                measurement: prior.measurement,
                plannedPercentage: plannedPercentage
            )
        } else {
            existing.append(
                DailyUsageRecord(
                    quotaID: quotaID,
                    bucketID: bucketID,
                    accountLabel: accountLabel,
                    date: date,
                    measurement: .notYet,
                    plannedPercentage: plannedPercentage
                )
            )
        }
        try await store.saveDailyUsage(existing)
    }
}
