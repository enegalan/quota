import AppKit
import Core
import Platform
import SwiftUI

/// Window identifiers the menu bar and the main window share.
enum QuotaWindowID {
    static let main = "main"
}

/// The management window: quotas, providers, create flow, calendar, policy.
///
/// Editing lives here rather than in the menu-bar popover: a status item has no
/// room for a period calendar or a custom policy, and stuffing them in made both
/// unusable.
///
/// Three columns, each answering one question: what exists, what is selected, and
/// everything there is to say about it. The quota list carries a bar and an
/// account for each quota because choosing between four quotas by name alone
/// means opening each one to find out which is which.
struct MainWindow: View {
    let model: AppModel
    let launchFailure: String?
    let delegate: AppDelegate

    enum SidebarItem: Hashable {
        case quotas
        case integrations
        case settings
    }

    @State private var sidebar: SidebarItem = .quotas
    @State private var selectedQuotaID: UUID?
    @State private var isCreating = false

    var body: some View {
        NavigationSplitView {
            List(selection: $sidebar) {
                Label("Quotas", systemImage: "chart.bar")
                    .tag(SidebarItem.quotas)
                Label("Integrations", systemImage: "puzzlepiece.extension")
                    .tag(SidebarItem.integrations)
                Label("Settings", systemImage: "gearshape")
                    .tag(SidebarItem.settings)
            }
            .navigationTitle("Quota")
            .frame(minWidth: LayoutMetrics.sidebarWidth)
        } detail: {
            Group {
                if let launchFailure {
                    LaunchFailureView(message: launchFailure)
                } else {
                    switch sidebar {
                    case .quotas:
                        quotasDetail
                    case .integrations:
                        integrationsDetail
                    case .settings:
                        settingsDetail
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .sheet(isPresented: $isCreating) {
            NavigationStack {
                QuotaCreationFlow(model: model)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { isCreating = false }
                        }
                    }
            }
            .frame(
                minWidth: LayoutMetrics.sheetWidth,
                idealWidth: LayoutMetrics.sheetWidth,
                maxWidth: LayoutMetrics.sheetWidth,
                maxHeight: LayoutMetrics.sheetMaxHeight,
                alignment: .top
            )
            // Hug short steps; the flow itself caps and scrolls the policy body
            // so this no longer clips weekly weights or the custom calendar.
            .fixedSize(horizontal: false, vertical: true)
        }
        .task {
            await model.load()
        }
        .background(ManagementWindowCloseMonitor(delegate: delegate))
    }

    @ViewBuilder
    private var quotasDetail: some View {
        if model.presentations.isEmpty {
            ContentUnavailableView {
                Label("No Quotas", systemImage: "chart.bar")
            } description: {
                Text("Create a quota after connecting an integration.")
            } actions: {
                Button {
                    isCreating = true
                } label: {
                    Label("Add Quota", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut("n", modifiers: .command)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HSplitView {
                quotaList
                    .frame(
                        minWidth: LayoutMetrics.quotaListWidth,
                        maxWidth: LayoutMetrics.quotaListWidth * 1.5
                    )
                detail
                    .frame(minWidth: LayoutMetrics.detailMinWidth)
            }
            .toolbar { quotaToolbar }
            .onAppear {
                if selectedQuotaID == nil {
                    selectedQuotaID = model.presentations.first?.id
                }
            }
            .onChange(of: model.presentations.map(\.id)) { _, ids in
                if let selectedQuotaID, !ids.contains(selectedQuotaID) {
                    self.selectedQuotaID = ids.first
                } else if selectedQuotaID == nil {
                    selectedQuotaID = ids.first
                }
            }
        }
    }

    private var quotaList: some View {
        List(selection: $selectedQuotaID) {
            ForEach(model.presentations) { presentation in
                QuotaListRow(presentation: presentation, model: model)
                    .tag(presentation.id)
            }
        }
        .listStyle(.sidebar)
    }

    /// The toolbar's refresh, written once.
    ///
    /// It was written twice in this file, and the two were free to drift: a
    /// refresh the quota list offers and a refresh the providers pane offers
    /// have to be the same action with the same shortcut, or ⌘R means one thing
    /// on one tab and another on the next.
    private var refreshButton: some View {
        Button {
            Task { await model.refreshAll() }
        } label: {
            Label("Refresh", systemImage: "arrow.clockwise")
        }
        .keyboardShortcut("r", modifiers: .command)
        .disabled(model.isRefreshing)
        .help("Ask every integration for a new reading (⌘R)")
    }

    @ToolbarContentBuilder
    private var quotaToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            refreshButton
            Button {
                isCreating = true
            } label: {
                Label("Add Quota", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: .command)
            .help("Create a quota (⌘N)")
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let presentation = selectedPresentation {
            ScrollView {
                QuotaDetailView(
                    presentation: presentation,
                    calendar: model.calendar(for: presentation),
                    calendarGrid: model.userCalendar,
                    reference: model.reference,
                    model: model
                )
                // One detail per quota: otherwise switching the selection keeps
                // the previous Usage chart and selected day on the wrong quota.
                .id(presentation.id)
                .padding(LayoutMetrics.windowPadding)
            }
        } else {
            ContentUnavailableView("Select a quota", systemImage: "chart.bar")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var selectedPresentation: QuotaPresentation? {
        guard let selectedQuotaID else { return model.presentations.first }
        return model.presentations.first { $0.id == selectedQuotaID }
    }

    private var integrationsDetail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutMetrics.sectionSpacing) {
                Text("Integrations")
                    .font(.title2.weight(.semibold))
                ProviderManagementView(sections: model.sections, model: model)
                if let lastError = model.lastError {
                    ErrorBanner(message: lastError)
                }
            }
            .padding(LayoutMetrics.windowPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                refreshButton
                Button {
                    Task { await model.updateAll() }
                } label: {
                    Label("Update All", systemImage: "arrow.down.circle")
                }
                .disabled(model.isUpdatingAll || !model.hasUpdatesAvailable)
                .help("Install the latest version of every integration")
            }
        }
    }

    private var settingsDetail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutMetrics.sectionSpacing) {
                Text("Settings")
                    .font(.title2.weight(.semibold))
                SettingsView(model: model)
                if let lastError = model.lastError {
                    ErrorBanner(message: lastError)
                }
            }
            .padding(LayoutMetrics.windowPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Hands the management window to the delegate, which hides the Dock icon when it closes.
private struct ManagementWindowCloseMonitor: NSViewRepresentable {
    let delegate: AppDelegate

    /// An empty host view whose window is the management window once mounted.
    func makeNSView(context: Context) -> NSView {
        WindowObserver(delegate: delegate)
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class WindowObserver: NSView {
        weak var delegate: AppDelegate?

        init(delegate: AppDelegate) {
            self.delegate = delegate
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) {
            nil
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let window {
                delegate?.noteManagementWindow(window)
            }
        }
    }
}
