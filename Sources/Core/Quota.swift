import Foundation

/// The user's configuration for one metered resource: what it is, where it
/// comes from, and how its allowance is spread over the period.
///
/// A quota is what the user set up, not what a provider last reported. It holds
/// no usage figure and no reading timestamp, even though the stored schema has
/// fields for both, `currentUsagePercentage` and `usageUpdatedAt`, in the
/// rest.
///
/// That omission is deliberate, and it is the single most important
/// structural decision in this file. Three parts of the specification need
/// the two ideas kept apart: one keeps actual and planned usage as distinct
/// quantities, one lets the menu bar mark a past reading as explicitly stale,
/// and one makes stored data the single source of truth. A usage field on
/// `Quota` would have to be either copied from the latest snapshot, which is
/// a second copy that can disagree with the snapshot, or left behind, which
/// means the figure silently describes a different instant than the snapshot
/// it came from. Neither can satisfy all three, because a `Quota` cannot be
/// re-read to discover that its embedded number is out of date.
///
/// Actual usage therefore lives only in `UsageSnapshot`, and that separation is
/// preserved by the type system: the two values are composed at the UI layer into
/// a `QuotaSummary`, which is the only value the interface reads. Nothing can
/// consume a usage figure without also holding the snapshot it came from, and
/// with it the timestamp that makes staleness computable.
public struct Quota: Sendable, Hashable, Codable, Identifiable {
    public let id: UUID
    public let name: String
    public let providerID: ProviderID
    public let bucketID: String?
    public let period: QuotaPeriod
    public let policy: AllocationPolicy
    /// Days the user has taken out of the allocation, such as holidays.
    ///
    /// Stored beside the policy rather than inside it, so `even` and `weekly`
    /// keep deciding how the remaining days are weighted. A missing field in a
    /// file written before this existed decodes as an empty set.
    public let excludedDates: Set<LocalDate>
    public let createdAt: Date
    public let updatedAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case providerID
        case bucketID
        case period
        case policy
        case excludedDates
        case createdAt
        case updatedAt
    }

    /// - Throws: `QuotaDomainError.invalidIdentifier` when the bucket reference
    ///   is not a valid identifier. A quota may point at no bucket, in which case
    ///   the provider's primary bucket is used, but a blank one is a mistake.
    public init(
        id: UUID = UUID(),
        name: String,
        providerID: ProviderID,
        bucketID: String? = nil,
        period: QuotaPeriod,
        policy: AllocationPolicy,
        excludedDates: Set<LocalDate> = [],
        createdAt: Date,
        updatedAt: Date
    ) throws {
        if let bucketID, (try? ProviderID(bucketID)) == nil {
            throw QuotaDomainError.invalidIdentifier(bucketID)
        }

        self.id = id
        self.name = name
        self.providerID = providerID
        self.bucketID = bucketID
        self.period = period
        self.policy = policy
        self.excludedDates = excludedDates
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        providerID = try container.decode(ProviderID.self, forKey: .providerID)
        bucketID = try container.decodeIfPresent(String.self, forKey: .bucketID)
        period = try container.decode(QuotaPeriod.self, forKey: .period)
        policy = try container.decode(AllocationPolicy.self, forKey: .policy)
        let dates = try container.decodeIfPresent([LocalDate].self, forKey: .excludedDates) ?? []
        excludedDates = Set(dates)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(providerID, forKey: .providerID)
        try container.encodeIfPresent(bucketID, forKey: .bucketID)
        try container.encode(period, forKey: .period)
        try container.encode(policy, forKey: .policy)
        try container.encode(excludedDates.sorted(), forKey: .excludedDates)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }

    /// The same quota with a corrected period, as the provider reported.
    ///
    /// Separate from the initializer so a period change reads as what it is —
    /// the provider moved the window, rather than a different quota having been
    /// created — and so the identifier, the policy and the creation date survive
    /// it without having to be passed along.
    public func withPeriod(_ period: QuotaPeriod, updatedAt: Date) -> Quota {
        Quota(
            copying: self,
            name: name,
            period: period,
            policy: policy,
            updatedAt: updatedAt
        )
    }

    /// The same quota, marked as having been read at `date`.
    public func withUpdatedAt(_ date: Date) -> Quota {
        Quota(copying: self, name: name, period: period, policy: policy, updatedAt: date)
    }

    /// The same quota with a different allocation policy.
    public func withPolicy(_ policy: AllocationPolicy, updatedAt: Date) -> Quota {
        Quota(copying: self, name: name, period: period, policy: policy, updatedAt: updatedAt)
    }

    /// The same quota under a different name.
    ///
    /// Separate from creating a new quota so readings, plan, and identity stay
    /// put: renaming is a label change, not a replacement of the thing that was
    /// being watched.
    public func withName(_ name: String, updatedAt: Date) -> Quota {
        Quota(copying: self, name: name, period: period, policy: policy, updatedAt: updatedAt)
    }

    /// The same quota watching a different limit of the same provider.
    ///
    /// Used when a provider renames or replaces a pool id: the quota stays, and
    /// only the watched bucket moves, so history and policy are not discarded.
    public func withBucketID(_ bucketID: String?, updatedAt: Date) -> Quota {
        Quota(
            copying: self,
            name: name,
            bucketID: bucketID,
            period: period,
            policy: policy,
            updatedAt: updatedAt
        )
    }

    /// The same quota with a different set of days taken out of the allocation.
    public func withExcludedDates(_ excludedDates: Set<LocalDate>, updatedAt: Date) -> Quota {
        Quota(
            copying: self,
            name: name,
            period: period,
            policy: policy,
            excludedDates: excludedDates,
            updatedAt: updatedAt
        )
    }

    /// A copy of a quota that is already valid, with fields replaced.
    ///
    /// Skips the initializer's checks because there is nothing to check: every
    /// field is either carried over from a quota that passed them or is a
    /// `QuotaPeriod`, which validates itself on construction. Going through the
    /// public initializer would mean force-unwrapping a throw that cannot
    /// happen, which reads as a place where something can.
    private init(
        copying source: Quota,
        name: String,
        bucketID: String? = nil,
        period: QuotaPeriod,
        policy: AllocationPolicy,
        excludedDates: Set<LocalDate>? = nil,
        updatedAt: Date
    ) {
        id = source.id
        self.name = name
        providerID = source.providerID
        self.bucketID = bucketID ?? source.bucketID
        self.period = period
        self.policy = policy
        self.excludedDates = excludedDates ?? source.excludedDates
        createdAt = source.createdAt
        self.updatedAt = updatedAt
    }
}
