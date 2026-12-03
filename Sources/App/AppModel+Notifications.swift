import Core
import Foundation
import Platform

extension AppModel {
    /// Evaluates notification policy against the presentations just loaded.
    ///
    /// Delivers through the system channel only when the master switch is on
    /// and the channel is available.
    ///
    /// One evaluation at a time, each starting after the previous one has
    /// recorded what it delivered. Each reads the presentations and the
    /// announced state as they are when it starts, so an older evaluation can
    /// never reconcile with a holding set that a newer reading has replaced.
    func evaluateNotifications() async {
        let previous = notificationEvaluationTask
        let task = Task {
            await previous?.value
            await self.evaluateNotificationsNow()
        }
        notificationEvaluationTask = task
        await task.value
    }

    private func evaluateNotificationsNow() async {
        let generation = notificationPreferencesGeneration
        let preferences = await (try? environment.preferences.load()) ?? .default
        guard preferences.notificationsEnabled else { return }

        let request = await notificationRequest(preferences: preferences)
        let holding = NotificationPolicy.holding(request)
        await deliverNotifications(request: request, holding: holding, generation: generation)
    }

    /// Loads notification settings for the settings surface.
    func notificationSettings() async -> NotificationSettings {
        let preferences = await (try? environment.preferences.load()) ?? .default
        return preferences.notificationSettings
    }

    /// Replaces per-kind notification settings.
    func setNotificationSettings(_ settings: NotificationSettings) async {
        notificationPreferencesGeneration += 1
        await perform {
            try await self.savePreferences {
                let current = try await self.environment.preferences.load()
                try await self.environment.preferences.save(current.withNotificationSettings(settings))
            }
        }
        // Again after the write: an evaluation that began during it took the
        // first bump but may have read the preferences before the save.
        notificationPreferencesGeneration += 1
        await evaluateNotifications()
    }

    /// Turns a kind on or off.
    func setNotificationKind(_ kind: NotificationKind, enabled: Bool) async {
        await updateNotificationSettings { settings in
            if enabled {
                settings.enabledKinds.insert(kind)
            } else {
                settings.enabledKinds.remove(kind)
            }
        }
    }

    /// Changes the daily-share warning threshold.
    func setDailyShareThreshold(_ threshold: Double) async {
        await updateNotificationSettings { $0.dailyShareThreshold = threshold }
    }

    /// Applies one change to the settings read inside the serialized write.
    ///
    /// Read there rather than before it, so two quick edits — a toggle and a
    /// threshold, or two toggles — each apply to what the other saved instead
    /// of to a snapshot taken before either.
    private func updateNotificationSettings(
        _ change: @escaping @Sendable (inout NotificationSettings) -> Void
    ) async {
        notificationPreferencesGeneration += 1
        await perform {
            try await self.savePreferences {
                let current = try await self.environment.preferences.load()
                var settings = current.notificationSettings
                change(&settings)
                try await self.environment.preferences.save(current.withNotificationSettings(settings))
            }
        }
        // Again after the write: an evaluation that began during it took the
        // first bump but may have read the preferences before the save.
        notificationPreferencesGeneration += 1
        await evaluateNotifications()
    }

    /// Asks the system for notification permission when the user turns alerts on.
    func requestSystemNotificationPermissionIfNeeded() async {
        guard let system = environment.notificationDeliverer as? SystemNotificationDeliverer else {
            return
        }
        let granted = await system.requestAuthorization()
        systemNotificationsUnavailable = !granted
    }

    /// Builds the shared policy request for the current presentations.
    private func notificationRequest(
        preferences: Preferences
    ) async -> NotificationPolicy.Request {
        let already = await (try? environment.notifications.alreadyAnnounced()) ?? [:]
        let conditions = await providerConditions(disabled: preferences.disabledProviders)
        return NotificationPolicy.Request(
            summaries: presentations.map(\.summary),
            conditions: conditions,
            settings: preferences.notificationSettings,
            alreadyAnnounced: already,
            // The clock at decision time, not `reference`: a load can take
            // long enough for the reading to go stale before delivery.
            now: environment.now(),
            calendar: userCalendar
        )
    }

    /// Delivers pending events and records what was shown.
    private func deliverNotifications(
        request: NotificationPolicy.Request,
        holding: [NotificationEvent],
        generation: Int
    ) async {
        let pending = NotificationPolicy.events(request)
        let unverifiable = NotificationPolicy.unverifiableQuotaIDs(request)
        // Checked even with nothing to send, so Settings reflects the channel.
        let available = await environment.notificationDeliverer.isAvailable
        systemNotificationsUnavailable = !available
        // Rechecked after the wait, just before delivery: preferences changed
        // since this evaluation began, so its events may be ones the user has
        // just turned off. The evaluation that change queued replaces it.
        guard generation == notificationPreferencesGeneration else { return }
        let delivered = available && !pending.isEmpty
            ? await environment.notificationDeliverer.deliver(pending)
            : []
        try? await environment.notifications.record(
            delivered: delivered,
            holding: holding,
            unverifiable: unverifiable,
            at: request.now
        )
    }

    /// Maps provider records into the policy's vocabulary.
    private func providerConditions(disabled: Set<String>) async -> [ProviderCondition] {
        var result: [ProviderCondition] = []
        for presentation in presentations {
            let providerID = presentation.summary.quota.providerID
            let record = try? await environment.providers.provider(providerID)
            let need: ProviderCondition.Need = switch record?.lastFailure?.code {
            case .notAuthenticated:
                .authenticationRequired
            case .authenticationFailed:
                .authenticationExpired
            default:
                .none
            }
            result.append(
                ProviderCondition(
                    quotaID: presentation.id,
                    providerID: providerID.rawValue,
                    need: need,
                    isEnabled: !disabled.contains(providerID.rawValue)
                )
            )
        }
        return result
    }
}
