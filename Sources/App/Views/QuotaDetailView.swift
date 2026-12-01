import Core
import Platform
import SwiftUI

/// Full quota detail for the main window: figures, today, calendar, policy, remove.
///
/// One section per card, in the order the questions are asked: how much of the
/// allowance is gone, how much of today is left, what was planned for any given
/// day, and how the plan is set.
///
/// There is no list of the coming days. Every day of the period has its own share
/// and the calendar below shows that share on the day it belongs to, so a list of
/// the same figures in a column was a second way to read one thing — and a second
/// way that grew with the period: a yearly quota would have listed three hundred
/// and sixty rows in front of the calendar that answers the same question.
struct QuotaDetailView: View {
    let presentation: QuotaPresentation
    let calendar: CalendarPresenter
    let calendarGrid: Calendar
    let reference: Date
    let model: AppModel

    @State private var selectedDate: LocalDate?
    @State private var isConfirmingDelete = false
    @State private var repointBucketID: String?
    @State private var usageHistory = UsageHistoryPresentation(
        bars: [],
        averagePercentage: nil,
        measuredDayCount: 0,
        unmeasuredDayCount: 0,
        watchingSince: nil,
        scaleMaximum: UsageConstants.percentageScale
    )

    private let formatter = PercentageFormatter()

    var body: some View {
        VStack(alignment: .leading, spacing: LayoutMetrics.sectionSpacing) {
            header
            usage
            SectionCard("Today") {
                TodayAllowanceView(
                    presentation: presentation,
                    showsTitle: false
                )
            }
            UsageHistorySection(history: usageHistory, selectedDate: $selectedDate)
            outlook
            PeriodCalendarSection(
                presenter: calendar,
                calendar: calendarGrid,
                selectedDate: $selectedDate,
                validation: presentation.summary.plan?.validation
            )
            PolicySection(
                presentation: presentation,
                calendar: calendarGrid,
                reference: reference,
                model: model
            )
            lastSynchronised
            removal
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task(id: "\(presentation.id)-\(model.loadGeneration)") {
            await reloadUsageHistory()
        }
    }

    private func reloadUsageHistory() async {
        let quotaID = presentation.id
        let bucketID = presentation.summary.quota.bucketID
            ?? presentation.summary.usage?.id
            ?? ""
        let account = presentation.accountLabel ?? ""
        let timeline = presentation.timeline
        let period = presentation.summary.usage?.period ?? presentation.summary.quota.period
        let plan = presentation.summary.plan
        let records: [DailyUsageRecord] = if account.isEmpty || bucketID.isEmpty {
            []
        } else {
            await (try? model.environment.dailyUsage.records(
                quotaID: quotaID,
                bucketID: bucketID,
                accountLabel: account
            )) ?? []
        }
        guard !Task.isCancelled else { return }
        usageHistory = UsageHistoryPresenter.present(
            UsageHistoryPresenter.Source(
                records: records,
                timeline: timeline,
                bucketID: bucketID.isEmpty ? nil : bucketID,
                period: period,
                plan: plan
            ),
            reference: reference,
            calendar: calendarGrid
        )
    }

    // MARK: Figures

    private var header: some View {
        VStack(alignment: .leading, spacing: LayoutMetrics.lineSpacing) {
            NameEditor(presentation: presentation, model: model)
                // One editor per quota: otherwise switching the selection keeps
                // the previous draft and leaves the field open on the wrong name.
                .id(presentation.id)
            if let limitName = presentation.limitName {
                Caption(text: limitName)
            }
            HStack(spacing: LayoutMetrics.unit) {
                ProviderMark(
                    providerID: presentation.summary.quota.providerID.rawValue,
                    size: LayoutMetrics.bodySize
                )
                Caption(
                    text: presentation.accountCaption.text,
                    isWarning: presentation.accountCaption.isWarning
                )
            }
        }
    }

    /// The two headline figures, with the bar that says how they relate.
    private var usage: some View {
        SectionCard("Allowance") {
            VStack(alignment: .leading, spacing: LayoutMetrics.barRowSpacing) {
                HStack(alignment: .firstTextBaseline, spacing: LayoutMetrics.sectionSpacing) {
                    figure(formatter.string(presentation.usagePercentage), "used", emphasised: true)
                    Spacer(minLength: 0)
                    figure(formatter.string(presentation.remainingPercentage), "remaining", emphasised: false)
                }
                UsageBar(
                    value: presentation.usagePercentage ?? 0,
                    maximum: UsageConstants.percentageScale,
                    tint: ShareTint.color(for: presentation.usagePercentage, of: UsageConstants.percentageScale)
                )
                if let unavailable {
                    Caption(text: unavailable, isWarning: true)
                    if !repointCandidates.isEmpty {
                        Picker("Watch instead", selection: $repointBucketID) {
                            Text("Choose a limit").tag(String?.none)
                            ForEach(repointCandidates, id: \.id) { bucket in
                                Text(bucket.displayName).tag(String?.some(bucket.id))
                            }
                        }
                        .onChange(of: repointBucketID) { _, newValue in
                            guard let newValue,
                                  let bucket = repointCandidates.first(where: { $0.id == newValue })
                            else { return }
                            Task {
                                await model.repointQuota(
                                    presentation.id,
                                    toBucketID: bucket.id,
                                    period: bucket.period
                                )
                                repointBucketID = nil
                            }
                        }
                    }
                }
            }
        }
    }

    private var repointCandidates: [UsageBucket] {
        let taken = Set(
            model.presentations
                .filter {
                    $0.id != presentation.id
                        && $0.summary.quota.providerID == presentation.summary.quota.providerID
                }
                .compactMap(\.summary.quota.bucketID)
        )
        return (presentation.summary.snapshot?.buckets ?? []).filter { !taken.contains($0.id) }
    }

    /// What to say when the provider has stopped reporting this quota's limit.
    ///
    /// Named, so the user can tell which of a provider's limits has gone rather
    /// than being told a quota of theirs has no reading — with several limits on
    /// one provider, "no data" would not say which. It is a warning and not an
    /// error because nothing has failed: the quota is intact and the figures it
    /// was last given are still the figures, and a limit that comes back is
    /// picked up again.
    private var unavailable: String? {
        presentation.unavailableBucketName.map {
            "The provider is no longer reporting \($0)."
        }
    }

    /// Draws one figure of the headline pair: a value with its caption.
    ///
    /// Both halves of the pair are built here so "used" and "remaining"
    /// cannot drift apart in type ramp, `emphasised` being the only
    /// difference between them. The caption is a separate `Text` rather than
    /// part of the value, because the value arrives already formatted: an
    /// absent reading has to stay a marker beside a word, not become the
    /// first word of a sentence.
    private func figure(_ value: String, _ label: String, emphasised: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: LayoutMetrics.lineSpacing) {
            Text(value)
                .font(.system(size: LayoutMetrics.headlineFigureSize, weight: emphasised ? .semibold : .regular))
                .monospacedDigit()
            Text(label)
                .font(.system(size: LayoutMetrics.footnoteSize))
                .foregroundStyle(.secondary)
        }
    }

    /// How far the period is from over, and when the provider resets it.
    ///
    /// The reset caption sits with the countdown because the two are the same
    /// question asked two ways: days remaining says how much time is left,
    /// and the reset instant says exactly when the clock the provider keeps
    /// turns over.
    private var outlook: some View {
        VStack(alignment: .leading, spacing: LayoutMetrics.lineSpacing) {
            OutlookRow(presentation: presentation, reference: reference, calendar: calendarGrid)
            if let reset = presentation.resetCaption(asOf: reference, calendar: calendarGrid) {
                Caption(text: reset)
            }
        }
    }

    // MARK: Footer

    private var lastSynchronised: some View {
        Caption(
            text: presentation.syncCaption(asOf: reference, calendar: calendarGrid),
            isWarning: presentation.syncIsWarning(asOf: reference)
                || unavailable != nil
        )
    }

    /// Removal, behind a confirmation that says what it costs.
    ///
    /// A destructive action at the end of a long page, in a place a user reaches
    /// by scrolling past everything else, rather than a button beside the figures
    /// they are looking at.
    @ViewBuilder
    private var removal: some View {
        if isConfirmingDelete {
            NoticeCard(
                title: "Remove \(presentation.summary.quota.name)?",
                message: "Its readings and plan are deleted. This cannot be undone."
            ) {
                HStack(spacing: LayoutMetrics.actionSpacing) {
                    Button("Cancel") { isConfirmingDelete = false }
                        .buttonStyle(.bordered)
                    Button("Remove", role: .destructive) {
                        Task { await model.deleteQuota(presentation.id) }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        } else {
            Button("Remove Quota", role: .destructive) {
                isConfirmingDelete = true
            }
            .buttonStyle(.bordered)
        }
    }
}

/// Period calendar with month navigation and a selected-day strip.
struct PeriodCalendarSection: View {
    let presenter: CalendarPresenter
    let calendar: Calendar
    @Binding var selectedDate: LocalDate?
    /// The plan's own verdict on itself, when it has one to give.
    ///
    /// A warning rather than a figure, and the only thing about the plan the grid
    /// cannot say: every day can show its own share and a plan that does not add
    /// up still looks like a month of perfectly ordinary days. It sits above the
    /// grid because it is a statement about all of them.
    var validation: AllocationValidation?

    var body: some View {
        SectionCard("Calendar") {
            VStack(alignment: .leading, spacing: LayoutMetrics.rowSpacing) {
                if let validation {
                    AllocationValidationView(validation: validation)
                }
                MonthCalendarView(
                    presenter: presenter,
                    calendar: calendar,
                    selected: selectedDate,
                    onSelect: { date in
                        selectedDate = selectedDate == date ? nil : date
                    },
                    showsNavigation: true
                )
                if let selectedDate {
                    DateDetailView(
                        day: presenter.day(selectedDate),
                        calendar: calendar
                    )
                } else {
                    Caption(text: "Select a day for planned and spent. Click again to clear.")
                }
            }
        }
    }
}
