// swiftlint:disable file_length
import Core
import Platform
import ServiceManagement
import SwiftUI

// swiftlint:disable type_body_length
/// User-level settings: notifications, refresh interval, and update checks.
///
/// Shared by the management-window sidebar and the macOS Settings window, so
/// both surfaces edit the same preferences through the same model.
struct SettingsView: View {
    let model: AppModel

    @State private var notificationsEnabled = PreferenceConstants.defaultNotificationsEnabled
    @State private var notificationSettings = PreferenceConstants.defaultNotificationSettings
    @State private var integrationIntervals: [String: TimeInterval] = [:]
    @State private var suggestedIntervals: [String: TimeInterval] = [:]
    @State private var automaticUpdateChecksEnabled =
        PreferenceConstants.defaultAutomaticUpdateChecksEnabled
    @State private var reload = SettingsReloadCoordinator()
    @State private var loginItemStatus = SMAppService.mainApp.status
    @State private var loginItemError: String?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Form {
            launchSettings
            menuBarSettings
            MenuBarIntegrationSettings(model: model)
            notificationsSection

            Section {
                ForEach(connectedIntegrations) { listing in
                    HStack(alignment: .firstTextBaseline) {
                        Picker(listing.displayName, selection: pollSelection(for: listing.id)) {
                            Text(defaultLabel(for: listing.id)).tag(PollSelection.integrationDefault)
                            ForEach(UpdateConstants.refreshIntervalChoices, id: \.self) { seconds in
                                Text(Self.label(for: seconds)).tag(PollSelection.interval(seconds))
                            }
                        }
                        if listing.id == connectedIntegrations.first?.id {
                            SettingInfoButton(explanation: Self.refreshExplanation)
                        }
                    }
                }
                if connectedIntegrations.isEmpty {
                    Text("Connect an integration to choose how often it is refreshed.")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Refresh")
            }

            Section {
                HStack(alignment: .firstTextBaseline) {
                    Toggle(
                        isOn: writing(
                            $automaticUpdateChecksEnabled,
                            to: model.setAutomaticUpdateChecksEnabled
                        )
                    ) {
                        Label(
                            "Check for updates automatically",
                            systemImage: "arrow.down.app"
                        )
                    }
                    SettingInfoButton(
                        explanation: """
                        When on, Quota asks GitHub for the latest release about once \
                        a day. If a newer version is found and you have not been told \
                        about it yet, the release page opens in your browser. Quota \
                        does not download or install the update itself. When off, \
                        only Check Now runs a check.
                        """
                    )
                }

                HStack {
                    Button {
                        Task { await model.checkForUpdates(force: true) }
                    } label: {
                        Label("Check Now", systemImage: "magnifyingglass")
                    }
                    .disabled(model.isCheckingForUpdates)

                    Text(statusText)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if case .available = model.updateStatus {
                    Button {
                        model.openAvailableUpdate()
                    } label: {
                        Label("Open Download Page", systemImage: "safari")
                    }
                }
            } header: {
                Text("Updates")
            }
        }
        .formStyle(.grouped)
        .frame(maxWidth: LayoutMetrics.providerListWidth, alignment: .leading)
        .task { await reloadFromPreferences() }
        .onChange(of: model.loadGeneration) { _, _ in Task { await reloadFromPreferences() } }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                loginItemStatus = SMAppService.mainApp.status
            }
        }
    }

    private var launchSettings: some View {
        Section("Startup") {
            Toggle("Open Quota at login", isOn: Binding(
                get: { loginItemStatus == .enabled || loginItemStatus == .requiresApproval },
                set: { enabled in
                    do {
                        if enabled {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                        loginItemError = nil
                    } catch {
                        loginItemError = error.localizedDescription
                    }
                    loginItemStatus = SMAppService.mainApp.status
                }
            ))
            Text("Quota opens automatically when you sign in to your Mac.")
                .font(.caption)
                .foregroundStyle(.secondary)
            if loginItemStatus == .requiresApproval {
                Text("Allow Quota in Login Items in System Settings to finish setup.")
                    .font(.caption)
                Button("Open Login Items Settings") {
                    SMAppService.openSystemSettingsLoginItems()
                }
            }
            if let loginItemError {
                Text(loginItemError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .onAppear { loginItemStatus = SMAppService.mainApp.status }
    }

    private var notificationsSection: some View {
        Section {
            HStack(alignment: .firstTextBaseline) {
                Toggle(isOn: writing($notificationsEnabled, to: model.setNotificationsEnabled)) {
                    Label("Enable notifications", systemImage: "bell")
                }
                SettingInfoButton(
                    explanation: """
                    When on, Quota alerts you about the kinds you choose below. \
                    Alerts always appear in the menu bar popover; Notification \
                    Centre is used when macOS allows it. When off, nothing is \
                    announced.
                    """
                )
            }
            if model.systemNotificationsUnavailable, notificationsEnabled {
                Text("Notification Centre is unavailable for this build. Alerts still show in the popover.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ForEach(NotificationKind.allCases, id: \.self) { kind in
                Toggle(
                    isOn: kindBinding(kind),
                    label: { Text(Self.label(for: kind)) }
                )
                .disabled(!notificationsEnabled)
            }
            if notificationSettings.enabledKinds.contains(.dailyShareNearlySpent),
               notificationsEnabled
            {
                VStack(alignment: .leading, spacing: LayoutMetrics.rowSpacing) {
                    Text("Warn when \(Int(notificationSettings.dailyShareThreshold * 100))% of today's share is left")
                    Slider(
                        value: thresholdBinding,
                        in: NotificationConstants.minimumDailyShareThreshold
                            ... NotificationConstants.maximumDailyShareThreshold,
                        step: NotificationConstants.minimumDailyShareThreshold
                    )
                    .disabled(!notificationsEnabled)
                }
            }
        } header: {
            Text("Notifications")
        }
    }

    private func kindBinding(_ kind: NotificationKind) -> Binding<Bool> {
        Binding(
            get: { notificationSettings.enabledKinds.contains(kind) },
            set: { enabled in
                guard reload.isReady else { return }
                if enabled {
                    notificationSettings.enabledKinds.insert(kind)
                } else {
                    notificationSettings.enabledKinds.remove(kind)
                }
                reload.noteUserEdit()
                Task { await model.setNotificationKind(kind, enabled: enabled) }
            }
        )
    }

    private var thresholdBinding: Binding<Double> {
        Binding(
            get: { notificationSettings.dailyShareThreshold },
            set: { value in
                guard reload.isReady else { return }
                notificationSettings.dailyShareThreshold = value
                reload.noteUserEdit()
                var settings = notificationSettings
                settings.dailyShareThreshold = value
                Task { await model.setNotificationSettings(settings) }
            }
        )
    }

    private static func label(for kind: NotificationKind) -> String {
        switch kind {
        case .limitReached:
            "Limit reached"
        case .providerNeedsAction:
            "Sign-in required"
        case .dailyShareNearlySpent:
            "Today's share nearly spent"
        case .readingIsStale:
            "Reading is stale (popover only)"
        }
    }

    private var menuBarSettings: some View {
        Section {
            Toggle("Keep Quota running in the menu bar when closed", isOn: menuBarBinding(\.keepRunningOnClose))
            Text("Closing Quota hides its windows and Dock icon. Use Quit in the menu bar to exit completely.")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline) {
                Toggle("Show integration logos", isOn: menuBarBinding(\.showLogos))
                SettingInfoButton(explanation: Self.logosExplanation)
            }
            HStack(alignment: .firstTextBaseline) {
                Toggle("Show daily quota", isOn: showsDailyQuotaBinding)
                    .disabled(dailyQuotaSwitchIsDisabled)
                    .help(dailyQuotaSwitchIsDisabled ? Self.figureSwitchHelp : "")
                SettingInfoButton(explanation: Self.dailyQuotaExplanation)
            }
            HStack(alignment: .firstTextBaseline) {
                Toggle("Show available limits", isOn: showsAvailableLimitsBinding)
                    .disabled(availableLimitsSwitchIsDisabled)
                    .help(availableLimitsSwitchIsDisabled ? Self.figureSwitchHelp : "")
                SettingInfoButton(explanation: Self.availableLimitsExplanation)
            }
            HStack(alignment: .firstTextBaseline) {
                Picker("Show values", selection: menuBarBinding(\.valueMode)) {
                    Text("Used and total").tag(MenuBarPreferences.ValueMode.both)
                    Text("Used only").tag(MenuBarPreferences.ValueMode.used)
                    Text("Remaining only").tag(MenuBarPreferences.ValueMode.remaining)
                }
                SettingInfoButton(explanation: Self.valuesExplanation)
            }
        } header: {
            Text("Menu Bar")
        }
    }

    private static let logosExplanation = """
    When on, each integration in the menu bar starts with its logo. \
    When off, the integration name is shown instead.
    """

    private static let refreshExplanation = """
    How often Quota re-reads each connected integration. Each integration \
    has its own default; choose another value to override it, or Default to \
    return to ours. A shorter interval keeps figures fresher and sends more \
    requests; a longer one is quieter on the network.
    """

    private static let dailyQuotaExplanation = """
    When on, the menu bar includes today's allowance for the quotas \
    switched on under Integration Limits. Remaining is the amount planned \
    for today minus the amount used. Each integration keeps at least one \
    quota switched on. When off, those Today figures are hidden. If Show \
    available limits is also off, this switch stays on so the menu bar \
    keeps a figure.
    """

    private static let availableLimitsExplanation = """
    When on, the menu bar includes the limits switched on under Integration \
    Limits. Each integration keeps at least one limit switched on. When off, \
    those limit figures are hidden. If Show daily quota is also off, this \
    switch stays on so the menu bar keeps a figure.
    """

    private static let figureSwitchHelp = """
    At least one of Show daily quota and Show available limits must stay on.
    """

    private static let valuesExplanation = """
    The figures drawn for each limit and today's quota. Used and total shows \
    spend over the period (100%) for limits, and spend over the day's plan \
    for today's quota. Used only and remaining only show one figure. A \
    figure that has not been read yet is a dash.
    """

    /// A binding that writes one menu-bar preference through the model.
    private func menuBarBinding<Value>(_ keyPath: WritableKeyPath<MenuBarPreferences, Value>) -> Binding<Value> {
        Binding(
            get: { model.menuBarPreferences[keyPath: keyPath] },
            set: { value in model.updateMenuBarPreferences { $0[keyPath: keyPath] = value } }
        )
    }

    /// The daily switch, which stays on when it is the only figure shown.
    private var showsDailyQuotaBinding: Binding<Bool> {
        Binding(
            get: { model.menuBarPreferences.showDailyQuota },
            set: { enabled in
                model.updateMenuBarPreferences { $0.setShowsDailyQuota(enabled) }
            }
        )
    }

    /// The limits switch, which stays on when it is the only figure shown.
    private var showsAvailableLimitsBinding: Binding<Bool> {
        Binding(
            get: { model.menuBarPreferences.showAvailableLimits },
            set: { enabled in
                model.updateMenuBarPreferences { $0.setShowsAvailableLimits(enabled) }
            }
        )
    }

    private var dailyQuotaSwitchIsDisabled: Bool {
        let preferences = model.menuBarPreferences
        return preferences.showDailyQuota && !preferences.canTurnOffDailyQuota
    }

    private var availableLimitsSwitchIsDisabled: Bool {
        let preferences = model.menuBarPreferences
        return preferences.showAvailableLimits && !preferences.canTurnOffAvailableLimits
    }

    private var statusText: String {
        switch model.updateStatus {
        case .idle:
            " "
        case .checking:
            "Checking…"
        case .upToDate:
            "Quota is up to date."
        case .available(let version, _):
            "Version \(version) is available."
        case .failed(let message):
            message
        }
    }

    /// Binding that persists only user edits, not values applied by a reload.
    private func writing(
        _ value: Binding<Bool>,
        to write: @escaping @MainActor (Bool) async -> Void
    ) -> Binding<Bool> {
        Binding(
            get: { value.wrappedValue },
            set: { newValue in
                guard reload.isReady else { return }
                value.wrappedValue = newValue
                reload.noteUserEdit()
                Task { await write(newValue) }
            }
        )
    }

    private func reloadFromPreferences() async {
        let ticket = reload.begin()
        let notifications = await model.notificationsEnabled()
        let kinds = await model.notificationSettings()
        let intervals = await model.refreshIntervalsByIntegration()
        var suggestions: [String: TimeInterval] = [:]
        for listing in connectedIntegrations {
            if let suggested = await model.suggestedRefreshIntervalSeconds(for: listing.id) {
                suggestions[listing.id] = suggested
            }
        }
        let automatic = await model.automaticUpdateChecksEnabled()
        switch reload.finish(ticket) {
        case .ignore:
            return
        case .discard:
            return
        case .apply:
            notificationsEnabled = notifications
            notificationSettings = kinds
            integrationIntervals = intervals
            suggestedIntervals = suggestions
            automaticUpdateChecksEnabled = automatic
        }
    }

    private var connectedIntegrations: [ProviderListing] {
        model.sections.connected.sorted { $0.displayName < $1.displayName }
    }

    /// Suggested poll interval, or the app-wide default.
    private func defaultInterval(for integrationID: String) -> TimeInterval {
        suggestedIntervals[integrationID] ?? RefreshConstants.defaultPollInterval
    }

    /// Picker caption for the default interval choice.
    private func defaultLabel(for integrationID: String) -> String {
        "Default (\(Self.label(for: defaultInterval(for: integrationID))))"
    }

    /// Binding for a custom interval, or clearing it back to the default.
    private func pollSelection(for integrationID: String) -> Binding<PollSelection> {
        Binding(
            get: {
                guard let seconds = integrationIntervals[integrationID] else {
                    return .integrationDefault
                }
                return .interval(Self.nearestChoice(seconds))
            },
            set: { selection in
                guard reload.isReady else { return }
                reload.noteUserEdit()
                switch selection {
                case .integrationDefault:
                    integrationIntervals[integrationID] = nil
                    Task { await model.setRefreshInterval(nil, for: integrationID) }
                case .interval(let seconds):
                    integrationIntervals[integrationID] = seconds
                    Task { await model.setRefreshInterval(seconds, for: integrationID) }
                }
            }
        )
    }

    /// The offered interval closest to a stored preference.
    private static func nearestChoice(_ seconds: TimeInterval) -> TimeInterval {
        let choices = UpdateConstants.refreshIntervalChoices
        return choices.min(by: { abs($0 - seconds) < abs($1 - seconds) }) ?? seconds
    }

    /// A short label for a poll interval shown in the picker.
    private static func label(for seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        if minutes == 1 {
            return "1 minute"
        }
        if minutes < 60 {
            return "\(minutes) minutes"
        }
        let hours = minutes / 60
        return hours == 1 ? "1 hour" : "\(hours) hours"
    }
}

// swiftlint:enable type_body_length

/// One integration's poll interval, or its shipped default.
private enum PollSelection: Hashable {
    case integrationDefault
    case interval(TimeInterval)
}

/// A compact “i” that shows what changing a setting does.
struct SettingInfoButton: View {
    let explanation: String
    @State private var isPresented = false

    var body: some View {
        Button { isPresented.toggle() } label: {
            Image(systemName: "info.circle")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .help("About this setting")
        .accessibilityLabel("About this setting")
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            Text(explanation)
                .font(.callout)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: LayoutMetrics.settingsInfoPopoverWidth, alignment: .leading)
                .padding(LayoutMetrics.inset)
        }
    }
}
