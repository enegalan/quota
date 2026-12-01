import Core
import Foundation
import Platform

/// The result of asking a provider which limits can become quotas.
///
/// A failed read is not the same as a successful read that found only short
/// session windows: the creation flow has to explain them differently, and
/// Create must stay off until the outcome is known.
enum ProviderBucketDiscovery: Equatable, Sendable {
    /// The provider could not be read (missing account, fetch failure, …).
    case failed
    /// A reading arrived; `plannable` may be empty when every limit is too short.
    case succeeded(plannable: [UsageBucket])
}

/// Why a quota could not be created against the limit that was chosen.
///
/// Not a `QuotaDomainError`: the chosen limit was well formed when it was
/// offered; the provider simply no longer reports it, so the fix is to read
/// the provider again, not to pick a longer window.
enum QuotaCreationError: Error, Equatable, Sendable, LocalizedError {
    /// The provider's fresh reading carries no limit with this identifier.
    case bucketNoLongerReported(bucketID: String)

    var errorDescription: String? {
        switch self {
        case .bucketNoLongerReported(let bucketID):
            "The provider no longer reports the limit \(bucketID). Its limits have changed; choose the provider again to see the current ones."
        }
    }
}

/// The limits a provider meters, and which of them are already spoken for.
///
/// Its own file because this is the one reading the app takes before a quota
/// exists: it is how the creation flow knows which windows there are to offer,
/// and it is the only place the interface is told that two limits on one provider
/// may each have a quota of their own.
extension AppModel {
    /// Asks the provider which limits it meters, distinguishing failure from
    /// a successful reading with nothing long enough to plan.
    func discoverBuckets(forProviderID providerID: String) async -> ProviderBucketDiscovery {
        guard let snapshot = await fetchSnapshot(forProviderID: providerID) else {
            return .failed
        }
        return .succeeded(plannable: snapshot.buckets.filter(\.isPlannable))
    }

    /// The plannable limits a connected provider meters.
    ///
    /// Empty when the provider cannot be read *or* when every limit is shorter
    /// than a week. Prefer `discoverBuckets` when those outcomes must differ.
    func buckets(forProviderID providerID: String) async -> [UsageBucket] {
        if case .succeeded(let plannable) = await discoverBuckets(forProviderID: providerID) {
            return plannable
        }
        return []
    }

    /// Whether a provider already has a quota that was not tied to a named pool.
    ///
    /// This is the one quota that closes a provider off. A quota naming no pool
    /// watches whatever the provider calls primary, so a second quota on the same
    /// provider could only be reporting the same numbers, which is the pair of
    /// panels disagreeing about one reading that the repository refuses. A quota
    /// that *does* name a pool does not close the provider off, because a provider
    /// metering several limits is entitled to a quota for each of them.
    func hasUnboundQuota(forProviderID providerID: String) -> Bool {
        isWatched(providerID: providerID, bucketID: nil)
    }

    /// Whether some quota watches this provider's pool.
    ///
    /// One predicate for both questions, because the two answers are the same
    /// question asked with a different pool: "is the provider itself spoken for"
    /// is this with a nil pool. Written twice, the two could drift, and a
    /// provider would be closed off by one and open by the other.
    private func isWatched(providerID: String, bucketID: String?) -> Bool {
        presentations.contains {
            $0.summary.quota.providerID.rawValue == providerID
                && $0.summary.quota.bucketID == bucketID
        }
    }

    /// Whether this provider already has a quota watching that pool.
    ///
    /// The second half of the rule `hasUnboundQuota` starts: a provider is only
    /// closed off once every limit it meters is spoken for, and the picker is
    /// where that is decided, because a row cannot know which pools exist without
    /// reading the provider.
    func isWatched(providerID: String, bucketID: String) -> Bool {
        isWatched(providerID: providerID, bucketID: .some(bucketID))
    }

    /// Refuses a quota whose period or watched limit is too short to plan.
    ///
    /// A named limit must itself be plannable: a month-long fallback period
    /// must not smuggle a five-hour window into a quota. An unbound quota
    /// watches the provider's primary, so that primary must also be long
    /// enough to plan.
    func ensurePlannable(period: QuotaPeriod, bucketID: String?, providerID: String) async throws {
        guard period.isPlannable else {
            throw QuotaDomainError.periodTooShort
        }
        if let bucketID {
            try await ensurePlannableBucket(id: bucketID, providerID: providerID)
        } else {
            try await ensurePlannableUnboundQuota(providerID: providerID)
        }
    }

    /// Refuses a named limit that is shorter than a week.
    ///
    /// On a successful reading, the bucket is checked in the unfiltered snapshot
    /// so a known short limit (five_hour) is rejected even when no plannable
    /// limits remain. A failed reading falls back to the newest stored snapshot;
    /// if that too is missing, the call does not invent a refusal.
    func ensurePlannableBucket(id bucketID: String, providerID: String) async throws {
        if let snapshot = await fetchSnapshot(forProviderID: providerID) {
            guard let bucket = snapshot.buckets.first(where: { $0.id == bucketID }) else {
                throw QuotaCreationError.bucketNoLongerReported(bucketID: bucketID)
            }
            guard bucket.isPlannable else {
                throw QuotaDomainError.periodTooShort
            }
            return
        }
        if let stored = await storedBucket(id: bucketID, providerID: providerID),
           !stored.isPlannable
        {
            throw QuotaDomainError.periodTooShort
        }
    }

    /// Refuses creating an unbound quota whose primary limit is too short to plan.
    func ensurePlannableUnboundQuota(providerID: String) async throws {
        guard let snapshot = await fetchSnapshot(forProviderID: providerID) else {
            return
        }
        if !snapshot.buckets.contains(where: \.isPlannable) {
            throw QuotaDomainError.periodTooShort
        }
        if let primary = snapshot.primaryBucket, !primary.isPlannable {
            throw QuotaDomainError.periodTooShort
        }
    }

    /// A fresh usage snapshot for the provider, or nil when it cannot be read.
    private func fetchSnapshot(forProviderID providerID: String) async -> UsageSnapshot? {
        do {
            let provider = try ProviderID(providerID)
            guard let account = try await environment.providers.provider(provider)?
                .authenticatedAccountLabel
            else { return nil }
            let outcome = await environment.fetcher.fetchUsage(
                providerID: provider,
                accountLabel: account,
                localDate: LocalDate(date: reference, calendar: userCalendar)
            )
            guard case .success(let snapshot) = outcome.result else { return nil }
            return snapshot
        } catch {
            return nil
        }
    }

    /// The named bucket on the newest stored reading for this provider, if any.
    private func storedBucket(id bucketID: String, providerID: String) async -> UsageBucket? {
        let quotaIDs = Set(
            presentations
                .filter { $0.summary.quota.providerID.rawValue == providerID }
                .map(\.id)
        )
        guard !quotaIDs.isEmpty else { return nil }
        do {
            let records = try await environment.snapshots.all()
            return records
                .filter { quotaIDs.contains($0.quotaID) }
                .max { $0.snapshot.updatedAt < $1.snapshot.updatedAt }?
                .snapshot.bucket(id: bucketID)
        } catch {
            return nil
        }
    }
}
