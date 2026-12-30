import Core
import Foundation

/// What happens to the record of a reading once it has been accepted.
///
/// Split from the coordinator the way `SyncCoordinator+Reading` is: filing is the
/// half that can lose data, and keeping it in its own file is what makes the
/// question "what did this reading do to the stored state" answerable without
/// also reading what the interface is allowed to show.
extension SyncCoordinator {
    /// Notes that the provider answered, and which account it answered for.
    ///
    /// Against the provider rather than the quota: the schedule and the interface
    /// both ask "when did this provider last answer", and a quota reading does not
    /// answer it. Recorded here rather than at the call site so every path that
    /// files a reading records the answer, including the one a future caller adds.
    func recordSuccess(
        _ snapshot: UsageSnapshot,
        for quota: Quota,
        accountLabel: String
    ) async throws {
        guard let record = try await providers.provider(quota.providerID) else { return }
        try await providers.save(
            record.withSuccessfulSync(at: snapshot.updatedAt, accountLabel: accountLabel)
        )
    }

    /// Rebuilds the plan from the last stored reading, without asking the provider.
    ///
    /// An exclusion edit changes how the remaining allowance is split. That split
    /// has to follow the edit even when the next provider read fails, because the
    /// last reading is still the allowance the plan is dividing.
    public func replanFromStoredReading(quotaID: UUID) async throws {
        guard let quota = try await quotas.quota(id: quotaID),
              let provider = try await providers.provider(quota.providerID),
              let accountLabel = provider.authenticatedAccountLabel
        else { return }

        if let record = try await latestReading(of: quota, accountLabel: accountLabel),
           let bucket = record.snapshot.bucket(id: quota.bucketID)
        {
            try await replan(
                for: quota,
                bucket: bucket,
                at: now(),
                accountLabel: accountLabel
            )
            return
        }

        // The watched bucket is gone, so the last plan is the allowance still
        // on screen. Rebuild that plan with the new exclusions rather than
        // leaving today's share in place.
        guard let previous = try await plans.plan(quotaID: quota.id, accountLabel: accountLabel) else {
            return
        }
        // A repoint can move the quota onto another window before that bucket
        // has been read. The saved allowance belongs to the plan's period, so
        // it must not be spread across a different one.
        guard previous.period == quota.period else { return }
        let plan = try engine.plan(
            quotaID: quota.id,
            policy: quota.policy,
            period: previous.period,
            totalRemaining: previous.totalRemaining,
            asOf: now(),
            excludedDates: quota.excludedDates
        )
        try await plans.save(plan, accountLabel: accountLabel)
    }

    /// Recomputes the allocation plan from the reading just filed.
    ///
    /// Every successful snapshot, with nothing asked of the user:
    /// make the plan a consequence of the reading rather than something the user
    /// sets up, and a plan that waited for a button would be a plan that is
    /// wrong for as long as nobody presses it.
    ///
    /// Takes the bucket the quota reads rather than the snapshot, so neither the
    /// usage figure nor the window can come from a pool the user did not pick, and
    /// the reading's own instant rather than the clock, so a plan is computed as of
    /// the reading that justified it.
    func replan(
        for quota: Quota,
        bucket: UsageBucket,
        at instant: Date,
        accountLabel: String
    ) async throws {
        let remaining = max(
            UsageConstants.percentageScale - bucket.usagePercentage,
            UsageConstants.minimumPercentage
        )
        // Not caught, and that is a decision: the only way the engine throws is
        // a negative allowance, and the value above is the difference of two
        // validated percentages, so it cannot be negative. Catching it here
        // would mean a plan silently not existing for a quota whose usage is
        // perfectly readable, which is the failure is most concerned with.
        let today = LocalDate(date: instant, calendar: calendar)
        // Read before the new plan replaces it: the stored plan is the one that
        // was in effect when the day began.
        let previousPlan = try await plans.plan(quotaID: quota.id, accountLabel: accountLabel)
        let plan = try engine.plan(
            quotaID: quota.id,
            policy: quota.policy,
            period: bucket.period,
            totalRemaining: remaining,
            asOf: instant,
            excludedDates: quota.excludedDates
        )
        let dayStartShare = try await dayStartShare(
            for: quota,
            bucket: bucket,
            at: instant,
            accountLabel: accountLabel
        ) ?? previousPlan?.allocation(on: today)?.percentage
        try await plans.save(plan, accountLabel: accountLabel)
        if let share = dayStartShare ?? plan.allocation(on: today)?.percentage {
            try await dailyUsage.capturePlanned(
                quotaID: quota.id,
                bucketID: bucket.id,
                accountLabel: accountLabel,
                date: today,
                plannedPercentage: share
            )
        }
    }

    /// Today's share as planned from the last reading before the day began.
    ///
    /// The plan just computed spreads what is left *now*, after today's usage so
    /// far, so its share for today is smaller than the allowance the day started
    /// with. nil when no reading from before today exists in this period.
    private func dayStartShare(
        for quota: Quota,
        bucket: UsageBucket,
        at instant: Date,
        accountLabel: String
    ) async throws -> Double? {
        guard let timeline = try await timelines.timeline(
                  quotaID: quota.id, bucketID: bucket.id, accountLabel: accountLabel
              )?.timeline,
              let baseline = timeline.baselinePoint(bucketID: bucket.id, onOrBefore: instant, calendar: calendar),
              baseline.recordedAt >= bucket.period.start
        else { return nil }
        let dayStart = calendar.startOfDay(for: instant)
        let remaining = max(
            UsageConstants.percentageScale - baseline.usagePercentage,
            UsageConstants.minimumPercentage
        )
        let plan = try engine.plan(
            quotaID: quota.id,
            policy: quota.policy,
            period: bucket.period,
            totalRemaining: remaining,
            asOf: max(dayStart, bucket.period.start),
            excludedDates: quota.excludedDates
        )
        return plan.allocation(on: LocalDate(date: instant, calendar: calendar))?.percentage
    }

    /// Finishes the old cycle on the first reading of a new period.
    ///
    /// The old cycle's completed days are rolled up against the old period
    /// while their points still exist, and only then is the timeline pruned to
    /// the new window: pruning first would leave the last days of the cycle
    /// with nothing to measure them.
    func closeOutPeriod(
        of quota: Quota,
        bucketID: String,
        accountLabel: String,
        until newPeriod: QuotaPeriod
    ) async throws {
        if let existing = try await timelines.timeline(
            quotaID: quota.id, bucketID: bucketID, accountLabel: accountLabel
        )?.timeline {
            try await rollUpCompletedDays(
                timeline: existing,
                quota: quota,
                bucketID: bucketID,
                accountLabel: accountLabel,
                asOf: newPeriod.start
            )
        }
        try await timelines.prune(quotaID: quota.id, before: newPeriod.start)
    }

    /// Extends a bucket's timeline with this reading.
    ///
    /// Separate from the rest of filing a success because the timeline is the
    /// only part that has to merge with what is already there, and merging is
    /// where a period change would otherwise be mixed into the old cycle's
    /// points.
    func appendToTimeline(
        _ bucket: UsageBucket,
        at instant: Date,
        bucketID: String,
        quota: Quota,
        accountLabel: String
    ) async throws {
        let existing = try await timelines.timeline(
            quotaID: quota.id, bucketID: bucketID, accountLabel: accountLabel
        )?.timeline ?? UsageTimeline(points: [])
        let point = try TimelinePoint(
            recordedAt: instant,
            bucketID: bucketID,
            usagePercentage: bucket.usagePercentage
        )
        let updated = UsageTimeline(points: existing.points + [point])
        try await timelines.append(
            TimelineRecord(
                quotaID: quota.id,
                bucketID: bucketID,
                accountLabel: accountLabel,
                timeline: updated
            ),
            keepingAtMost: RefreshConstants.timelineRetention
        )
        try await rollUpCompletedDays(
            timeline: updated,
            quota: quota,
            bucketID: bucketID,
            accountLabel: accountLabel,
            asOf: instant
        )
    }

    /// Writes one permanent row per completed day the timeline can now measure.
    ///
    /// A day is written once, when it has ended. Today's row waits until tomorrow.
    /// Captures the plan's share for that day when a plan still carries it — on
    /// the first roll-up after the day ends the plan has usually already dropped
    /// past days, so planned shares are captured separately at day start when
    /// available on the stored plan.
    func rollUpCompletedDays(
        timeline: UsageTimeline,
        quota: Quota,
        bucketID: String,
        accountLabel: String,
        asOf instant: Date
    ) async throws {
        guard let yesterdayDate = calendar.date(
            byAdding: .day,
            value: -1,
            to: calendar.startOfDay(for: instant)
        ) else { return }
        let yesterday = LocalDate(date: yesterdayDate, calendar: calendar)
        let periodStart = LocalDate(date: quota.period.start, calendar: calendar)
        guard periodStart <= yesterday else { return }

        let plan = try await plans.plan(quotaID: quota.id, accountLabel: accountLabel)
        let existing = try await dailyUsage.records(
            quotaID: quota.id,
            bucketID: bucketID,
            accountLabel: accountLabel
        )
        let plannedByDate = Dictionary(
            uniqueKeysWithValues: existing.compactMap { record -> (LocalDate, Double)? in
                guard let planned = record.plannedPercentage else { return nil }
                return (record.date, planned)
            }
        )
        let days = timeline.dailyUsage(
            bucketID: bucketID,
            from: periodStart,
            to: yesterday,
            reference: instant,
            calendar: calendar
        )
        let records = days.map { day in
            DailyUsageRecord(
                quotaID: quota.id,
                bucketID: bucketID,
                accountLabel: accountLabel,
                date: day.date,
                measurement: day.measurement,
                plannedPercentage: plannedByDate[day.date]
                    ?? plan?.allocation(on: day.date)?.percentage
            )
        }
        try await dailyUsage.finalizeDays(records)
    }
}
