// swiftlint:disable file_length
import Core
import Foundation
import Observation
import Platform

/// The single object every view reads from.
///
/// One observable object holding derived state: a view asks the model for a
/// `QuotaPresentation` or a `ProviderSections` and gets values, never a
/// repository and never a coordinator. That is what keeps the interface from
/// growing provider-shaped conditionals, because nothing in a view is in a
/// position to make one.
///
/// State is derived on demand from the store and published as plain values.
/// Nothing here caches a reading the store could not produce again, so a refresh
/// that changes nothing on disk changes nothing on screen, and there is no
/// second copy of the truth to fall out of step.
@Observable
@MainActor
final class AppModel { // swiftlint:disable:this type_body_length
    /// Every quota the app knows about, ready to render.
    private(set) var presentations: [QuotaPresentation] = []
    private(set) var unplannedIntegrations: [UnplannedIntegration] = []
    @ObservationIgnored private var unplannedAttempts: [String: Date] = [:]
    private(set) var menuBarPreferences = MenuBarPreferences()
    /// The preferences save in flight, and which save is the latest.
    ///
    /// Held here so `load()` can see them. Not private: the save queue lives in
    /// `AppModel+Preferences`, and a private property is invisible to that file.
    @ObservationIgnored var menuBarSaveTask: Task<Void, Never>?
    @ObservationIgnored var menuBarSaveToken: UUID?
    /// The notification evaluation in flight. Not private: it is chained in
    /// `AppModel+Notifications`.
    @ObservationIgnored var notificationEvaluationTask: Task<Void, Never>?
    /// Bumped whenever a notification preference changes, so an evaluation
    /// begun under the old preferences can tell it no longer speaks for them.
    @ObservationIgnored var notificationPreferencesGeneration = 0

    /// The packaged providers split into available, installed, and connected.
    private(set) var sections = ProviderSections(available: [], installed: [], connected: [])

    /// What the user is looking at, when something is wrong.
    var lastError: String?

    /// Whether a refresh is in flight, so the interface can say so rather than
    /// appearing to ignore a click.
    private(set) var isRefreshing = false

    /// Whether "update all" is in flight, so its button can disable itself while
    /// the integrations are being replaced one at a time.
    var isUpdatingAll = false

    /// Whether any packaged provider this build offers has an update waiting.
    ///
    /// Used to disable "Update All" when there is nothing to do, so the button
    /// is never a no-op the user has to discover is a no-op.
    var hasUpdatesAvailable: Bool {
        sections.all.contains { $0.state == .updateAvailable }
    }

    /// The provider currently connecting or disconnecting, if any.
    ///
    /// Shown on the row so Connect is not a silent wait while the plugin starts
    /// and answers.
    var busyProviderID: String?

    /// What the last update check found, for the settings surface.
    var updateStatus: UpdateStatus = .idle

    /// Whether an update check is already in flight.
    var isCheckingForUpdates = false

    /// Whether the system channel refused or is unavailable in this build.
    var systemNotificationsUnavailable = false

    /// The user's calendar, resolved once.
    let userCalendar: Calendar

    /// The instant every figure on screen is relative to.
    ///
    /// Taken when a load starts and held until the next one, so a popover cannot
    /// show a "days remaining" computed at open beside an "updated N minutes ago"
    /// computed after a re-render a minute later.
    private(set) var reference: Date

    /// How many times everything has been re-read.
    ///
    /// Counted at the end of a load, not at its beginning, and that is the whole
    /// point of it: a view that reloads when this changes reads the data the
    /// load has just finished reading. A view keyed on the instant instead
    /// reloads while the load is still running, and reads what was there before
    /// it — which is how a provider's page kept showing the state its own
    /// update had just replaced.
    private(set) var loadGeneration = 0

    /// The one bundled-provider refresh for this launch, if started.
    ///
    /// Created before the first await so overlapping `load()` calls share it,
    /// and kept after completion so a failed refresh is not retried.
    @ObservationIgnored private var bundledProviderRefreshTask: Task<Void, Never>?

    /// Whether any quota exists, which is what the first-launch screen keys on.
    var isEmpty: Bool {
        presentations.isEmpty
    }

    /// The quota the user has chosen the menu bar item to speak for.
    ///
    /// Nil until they choose, and kept as the raw stored id rather than as a
    /// quota, so the resolution below stays in one place and a stale id cannot
    /// quietly become a different quota than the one that was picked.
    private(set) var menuBarQuotaID: UUID?

    /// The quota the menu bar item speaks for.
    ///
    /// The one the user picked, and the first quota when they have not picked —
    /// never the most used and never the one with the least left, because any
    /// rule for choosing which quota that number comes from would be a rule the
    /// user cannot see or predict. With several quotas the popover is one click
    /// away and lists them all.
    ///
    /// A stored id that no longer names a quota falls back to the first rather
    /// than to nothing: a menu bar item with no number in it says the app is
    /// broken, and the first quota is a figure the user can check against the
    /// window. The stored id is left alone so a quota that comes back is picked
    /// up again.
    var primaryPresentation: QuotaPresentation? {
        guard let menuBarQuotaID else { return presentations.first }
        return presentations.first { $0.id == menuBarQuotaID } ?? presentations.first
    }

    let environment: AppEnvironment

    /// How the model asks GitHub for the latest release.
    let releaseFetcher: any LatestReleaseFetching

    init(
        environment: AppEnvironment,
        releaseFetcher: (any LatestReleaseFetching)? = nil
    ) {
        self.environment = environment
        self.releaseFetcher = releaseFetcher ?? GitHubLatestReleaseFetcher(
            userAgent: "Quota/\(BundleConstants.applicationVersion)"
        )
        userCalendar = environment.calendar
        reference = environment.now()
    }

    /// Reloads everything the interface shows.
    ///
    /// One call rather than one per view, because the popover, the menu bar
    /// item, and the settings area are three renderings of one state and a view
    /// that loaded its own would be a fourth copy of the truth.
    func load() async {
        do {
            reference = environment.now()
            let preferences = try await environment.preferences.load()
            if menuBarSaveTask == nil {
                menuBarPreferences = preferences.menuBar
            }
            menuBarQuotaID = preferences.menuBarQuotaID
            // Packaged providers can change bytes without a version bump. Refresh
            // those first so the list and the next reading speak for this build's
            // plugins rather than yesterday's still-active install. Once per
            // launch, including after failure: every concurrent load awaits the
            // same task before rebuilding provider state.
            if bundledProviderRefreshTask == nil {
                bundledProviderRefreshTask = Task {
                    await self.refreshBundledProviderBinaries(preferences: preferences)
                }
            }
            await bundledProviderRefreshTask?.value
            // The provider list is read before the quota panels, and on its own:
            // it depends on nothing but the store, and a panel that cannot be
            // built must not leave the list showing a provider that was updated
            // an hour ago — a provider whose state is stale is a provider the
            // user is offered an action for that has already happened.
            sections = try await environment.manager.sections(preferences: preferences)
            presentations = try await environment.presenter(at: reference).presentations()
            presentations = await enrich(presentations)
            var unplanned: [UnplannedIntegration] = []
            for listing in sections.connected where listing.state == .connected || listing.state == .synchronizing {
                guard let providerID = try? ProviderID(listing.id),
                      let account = try await environment.providers.provider(providerID)?.authenticatedAccountLabel,
                      !presentations.contains(where: {
                          $0.summary.quota.providerID == providerID && $0.accountLabel == account
                      }) else { continue }
                unplanned
                    .append(unplannedIntegrations.first { $0.integrationID == listing.id && $0.accountLabel == account }
                        ?? UnplannedIntegration(integrationID: listing.id, accountLabel: account))
            }
            unplannedIntegrations = unplanned
            unplannedAttempts = unplannedAttempts.filter { key, _ in unplanned.contains { $0.orderKey == key } }
            lastError = nil
            await evaluateNotifications()
        } catch {
            report(error)
        }
        // Counted here, at the end, so that a view waiting for fresh data waits
        // for the load to have finished reading it.
        loadGeneration += 1
    }

    /// Writes menu-bar preferences. The setter is private, and the save queue
    /// lives in another file.
    func storeMenuBarPreferences(_ preferences: MenuBarPreferences) {
        menuBarPreferences = preferences
    }

    /// Writes the menu-bar quota. The setter is private, and pinning lives in
    /// another file.
    func storeMenuBarQuotaID(_ id: UUID?) {
        menuBarQuotaID = id
    }

    /// Adds sync status from the provider record and continuity map.
    private func enrich(_ base: [QuotaPresentation]) async -> [QuotaPresentation] {
        let preferences = await (try? environment.preferences.load()) ?? .default
        let continuity = QuotaContinuity(
            quotas: environment.quotas,
            snapshots: environment.snapshots,
            timeline: environment.timelines,
            installed: environment.installed,
            disabledProviders: preferences.disabledProviders
        )
        let unrefreshable = await (try? continuity.unrefreshable()) ?? []
        let byQuota = Dictionary(uniqueKeysWithValues: unrefreshable.map { ($0.quotaID, $0) })

        var result: [QuotaPresentation] = []
        for presentation in base {
            var syncStatus: String?
            var isWarning = false
            if let blocked = byQuota[presentation.id] {
                syncStatus = continuityMessage(for: blocked.reason)
                isWarning = true
            } else if let record = try? await environment.providers.provider(
                presentation.summary.quota.providerID
            ), let failure = record.lastFailure {
                let age = record.lastSyncAt.map { reference.timeIntervalSince($0) } ?? 0
                syncStatus = RelativeTime().describeFailure(age: age)
                isWarning = true
                if failure.code == .authenticationFailed || failure.code == .notAuthenticated {
                    syncStatus = "Sign in again to refresh. " + (syncStatus ?? "")
                }
            }
            result.append(
                presentation.withSyncStatus(syncStatus, isWarning: isWarning)
            )
        }
        return result
    }

    /// Reads every quota, and reloads what the readings changed.
    ///
    /// Guarded rather than merely sequential: a user who clicks refresh twice
    /// because nothing appeared to happen gets one read, not two, and the
    /// second click is not mistaken for impatience to be answered with more
    /// requests.
    func refreshAll() async {
        await runRefresh(trigger: .manual)
    }

    /// Reads the quotas whose schedule has come round, for the timer.
    func refreshDue() async {
        await runRefresh(trigger: .scheduleElapsed)
    }

    /// Reads every quota, for a launch or a popover opening.
    func refreshOnAppear() async {
        await runRefresh(trigger: .popoverOpened)
    }

    /// Reads connected integrations that have no quota yet, so the menu bar has figures after launch.
    func refreshUnplannedIfNeeded() async {
        await refreshUnplanned(trigger: .launch)
    }

    /// Plans, executes, and finishes a refresh for one trigger.
    func runRefresh(trigger: RefreshTrigger) async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        var failure: Error?
        do {
            let quotaIDs = try await environment.planner.plan(for: trigger)
            await environment.planner.begin(quotaIDs)
            _ = try? await environment.coordinator.refresh(quotaIDs: quotaIDs)
            await environment.planner.finish(quotaIDs)
        } catch {
            failure = error
        }
        await load()
        await refreshUnplanned(trigger: trigger)
        // After the reload, for the same reason `perform` puts its failure
        // there: the reload clears the error, and a refresh that failed with no
        // reason shown is a refresh that failed silently.
        lastError = failure?.localizedDescription
    }

    /// Reads each visible connected integration that still has no quota.
    private func refreshUnplanned(trigger: RefreshTrigger) async {
        for integration in unplannedIntegrations where isIntegrationShownInMenuBar(integration.integrationID) {
            // Every read launches the provider's plugin, so no trigger reads without a
            // floor: an explicit refresh waits out the minimum poll interval, and
            // anything automatic (opening the popover included) the configured one.
            let interval = trigger == .manual
                ? RefreshConstants.minimumPollInterval
                : await refreshIntervalSeconds(for: integration.integrationID)
            let now = environment.now()
            if let last = unplannedAttempts[integration.orderKey], now.timeIntervalSince(last) < interval {
                continue
            }
            guard let id = try? ProviderID(integration.integrationID) else { continue }
            unplannedAttempts[integration.orderKey] = now
            let outcome = await environment.fetcher.fetchUsage(
                providerID: id,
                accountLabel: integration.accountLabel,
                localDate: LocalDate(date: now, calendar: userCalendar)
            )
            guard let index = unplannedIntegrations.firstIndex(where: { $0.orderKey == integration.orderKey })
            else { continue }
            switch outcome.result {
            case .success(let snapshot):
                unplannedIntegrations[index].snapshot = snapshot
                unplannedIntegrations[index].failed = false
            case .failure:
                unplannedIntegrations[index].failed = true
            }
        }
    }

    /// A calendar over one quota, at the instant the last load used.
    func calendar(for presentation: QuotaPresentation) -> CalendarPresenter {
        presentation.calendar(calendar: userCalendar, reference: reference)
    }

    // MARK: - creating a quota

    /// Creates a quota for an installed provider, and plans it.
    ///
    /// The period is the one the provider reported for this bucket. That is the
    /// whole point of asking before creating: a provider's cycle is anchored to a
    /// renewal and a pricing change can produce one shorter than a month, so the
    /// calendar month used to stand in for it was a guess the first refresh would
    /// correct. The caller passes the bucket's own period, and a nil one means the
    /// provider could not be read — where the month is not wrong so much as
    /// unconfirmed, and something still has to be drawn.
    @discardableResult
    func createQuota(
        named name: String,
        providerID: String,
        bucketID: String?,
        period: QuotaPeriod?,
        policy: AllocationPolicy
    ) async -> Bool {
        do {
            // Validated here rather than in the view: the packaged identifier is
            // the input, and a view that has to know an identifier can be
            // invalid is a view duplicating the domain's rules.
            let provider = try ProviderID(providerID)
            let resolved = try period ?? QuotaPeriod.month(containing: reference, calendar: userCalendar)
            try await ensurePlannable(period: resolved, bucketID: bucketID, providerID: providerID)
            let quota = try Quota(
                name: name,
                providerID: provider,
                bucketID: bucketID,
                period: resolved,
                policy: policy,
                createdAt: reference,
                updatedAt: reference
            )
            // `create`, not `save`: a second quota on a provider and bucket that
            // is already watched would read the same numbers as the first and
            // differ only in how they are divided, and two panels saying
            // different things about one set of readings is a question the
            // interface cannot answer honestly. The rule is in the repository so
            // it holds however the quota is created.
            try await environment.quotas.create(quota)
            await runRefresh(trigger: .manual)
            return true
        } catch {
            report(error)
            return false
        }
    }

    /// Removes a quota and the readings and plans that belonged to it.
    ///
    /// Deliberate: uninstalling a provider leaves quotas in place, so the
    /// only way to clear an orphaned panel is to delete the quota itself.
    /// Menu-bar daily selection is cleared as soon as the quota row is gone, so
    /// a later cleanup failure cannot leave a deleted quota still selected. A
    /// failed quota delete leaves the user's choice alone.
    func deleteQuota(_ id: UUID) async {
        let deleted = await perform {
            try await self.environment.quotas.delete(id: id)
        }
        guard deleted else { return }
        updateMenuBarPreferences { $0.deleteQuota(id) }
        await perform {
            try await self.environment.snapshots.delete(quotaID: id)
            try await self.environment.timelines.delete(quotaID: id)
            try await self.environment.plans.delete(quotaID: id)
        }
    }

    /// Replaces a quota's allocation policy and re-plans it.
    func updatePolicy(quotaID: UUID, policy: AllocationPolicy) async {
        do {
            guard let existing = try await environment.quotas.quota(id: quotaID) else {
                return
            }
            let now = environment.now()
            try await environment.quotas.save(existing.withPolicy(policy, updatedAt: now))
            await runRefresh(trigger: .manual)
        } catch {
            report(error)
        }
    }

    /// Adds days to a quota's exclusions and re-plans it.
    ///
    /// The stored quota is the base, not the calendar's copy: a view recreated
    /// before the last save has been reloaded would otherwise write a set that
    /// drops the exclusion saved a moment earlier.
    func excludeDates(quotaID: UUID, dates: Set<LocalDate>) async {
        await updateExcludedDates(quotaID: quotaID) { $0.union(dates) }
    }

    /// Removes days from a quota's exclusions and re-plans it.
    func includeExcludedDates(quotaID: UUID, dates: Set<LocalDate>) async {
        await updateExcludedDates(quotaID: quotaID) { $0.subtracting(dates) }
    }

    /// Replaces the days taken out of a quota's allocation and re-plans it.
    func updateExcludedDates(quotaID: UUID, dates: Set<LocalDate>) async {
        await updateExcludedDates(quotaID: quotaID) { _ in dates }
    }

    private func updateExcludedDates(
        quotaID: UUID,
        transform: (Set<LocalDate>) -> Set<LocalDate>
    ) async {
        do {
            guard let existing = try await environment.quotas.quota(id: quotaID) else {
                return
            }
            let now = environment.now()
            try await environment.quotas.save(
                existing.withExcludedDates(transform(existing.excludedDates), updatedAt: now)
            )
            do {
                try await environment.coordinator.replanFromStoredReading(quotaID: quotaID)
            } catch {
                // The save already landed. Reload so the calendar does not keep
                // the previous exclusions and overwrite the stored edit.
                await load()
                report(error)
                return
            }
            await load()
            await runRefresh(trigger: .manual)
        } catch {
            report(error)
        }
    }

    /// Renames a quota without touching its readings, plan, or what it watches.
    ///
    /// Trimmed and refused when blank, for the same reason Create is: a quota
    /// with no name is a row the list cannot tell apart from any other.
    func renameQuota(_ id: UUID, to name: String) async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        await perform {
            guard let existing = try await self.environment.quotas.quota(id: id),
                  existing.name != trimmed else { return }
            let now = self.environment.now()
            try await self.environment.quotas.save(existing.withName(trimmed, updatedAt: now))
        }
    }

    /// Points a quota at another limit of the same provider.
    ///
    /// Used when the watched limit disappeared or was renamed at the provider.
    /// Refused on the same terms as `create`: another quota on this provider
    /// already watches that bucket, or watches the provider unbound.
    func repointQuota(_ id: UUID, toBucketID bucketID: String, period: QuotaPeriod) async {
        await perform {
            guard let existing = try await self.environment.quotas.quota(id: id) else { return }
            let taken = try await self.environment.quotas.all().contains {
                $0.id != id
                    && $0.providerID == existing.providerID
                    && ($0.bucketID == nil || $0.bucketID == bucketID)
            }
            guard !taken else { return }
            let now = self.environment.now()
            let updated = existing
                .withBucketID(bucketID, updatedAt: now)
                .withPeriod(period, updatedAt: now)
            try await self.environment.quotas.save(updated)
        }
    }
}

extension AppModel {
    /// What to say about a quota that cannot be refreshed at all.
    ///
    /// Every branch ends by promising that the last known data is still on
    /// screen, because that is the user's actual question when a refresh
    /// stops happening, and an interface that says only "unable to
    /// synchronise" leaves them guessing whether their history is gone.
    ///
    /// Disabled and missing are named as specific states; `notInstalled` is
    /// not, because a provider that can be installed again is a different
    /// situation from one that will never answer. The default covers the
    /// states that arrive later rather than naming each one.
    private func continuityMessage(for state: ProviderState) -> String {
        switch state {
        case .disabled:
            "This integration was disabled. Last known data is still shown."
        case .missing:
            "This integration is no longer installed. Last known data is still shown."
        case .notInstalled:
            "Unable to synchronise. The integration is not installed."
        default:
            "Unable to synchronise. Last known data is still shown."
        }
    }
}
