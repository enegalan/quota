import AppKit
import Core
import SwiftUI

/// Period calendar with month navigation, day selection, and excluded days.
struct PeriodCalendarSection: View {
    let presenter: CalendarPresenter
    let calendar: Calendar
    @Binding var selectedDate: LocalDate?
    @Binding var selectedDates: Set<LocalDate>
    /// The plan's own verdict on itself, when it has one to give.
    ///
    /// A warning rather than a figure, and the only thing about the plan the grid
    /// cannot say: every day can show its own share and a plan that does not add
    /// up still looks like a month of perfectly ordinary days. It sits above the
    /// grid because it is a statement about all of them.
    var validation: AllocationValidation?
    let quotaID: UUID
    let excludedDates: Set<LocalDate>
    let model: AppModel

    @State private var selectionAnchor: LocalDate?
    @State private var isSaving = false
    /// True while the calendar itself is writing `selectedDate`, so a chart click
    /// can still collapse a range without undoing Shift-click.
    @State private var applyingCalendarSelection = false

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
                    selectedDates: selectedDates,
                    onSelect: select,
                    showsNavigation: true
                )
                selectionDetail
                exclusionControls
                excludedList
            }
        }
        .onChange(of: selectedDate) { _, newValue in
            if applyingCalendarSelection {
                applyingCalendarSelection = false
                syncSelection(from: newValue)
                return
            }
            guard let newValue else {
                selectedDates = []
                selectionAnchor = nil
                return
            }
            selectedDates = [newValue]
            selectionAnchor = newValue
        }
        .onChange(of: selectedDates) { _, dates in
            if dates.count <= 1 {
                selectionAnchor = dates.sorted().first
            }
        }
        .onChange(of: presenter.availableDates) { _, available in
            selectedDates = selectedDates.intersection(available)
            if let selectionAnchor, !available.contains(selectionAnchor) {
                self.selectionAnchor = selectedDates.sorted().last
            }
            if let selectedDate, !available.contains(selectedDate) {
                applyingCalendarSelection = true
                self.selectedDate = nil
            }
        }
    }

    @ViewBuilder
    private var selectionDetail: some View {
        if selectedDates.count > 1 {
            Caption(text: "\(selectedDates.count) days selected.")
        } else if let selectedDate {
            DateDetailView(
                day: presenter.day(selectedDate),
                calendar: calendar
            )
        } else {
            Caption(text: "Select a day for planned and spent. Shift-click a range, ⌘-click to add days.")
        }
    }

    @ViewBuilder
    private var exclusionControls: some View {
        if !selectionToToggle.isEmpty {
            Button(exclusionTitle) {
                Task { await toggleExclusion() }
            }
            .buttonStyle(.bordered)
            .disabled(isSaving)
        }
    }

    @ViewBuilder
    private var excludedList: some View {
        if !excludedDates.isEmpty {
            VStack(alignment: .leading, spacing: LayoutMetrics.lineSpacing) {
                Caption(text: "Excluded")
                ForEach(excludedDates.sorted(), id: \.description) { date in
                    HStack {
                        Text(date.description)
                            .font(.system(size: LayoutMetrics.footnoteSize))
                        Spacer(minLength: 0)
                        Button("Include") {
                            Task { await include(date) }
                        }
                        .buttonStyle(.borderless)
                        .disabled(isSaving)
                    }
                }
            }
        }
    }

    private var selectionToToggle: Set<LocalDate> {
        let available = presenter.availableDates
        let inPeriod = selectedDates.filter { available.contains($0) }
        if !inPeriod.isEmpty {
            return inPeriod
        }
        if let selectedDate, available.contains(selectedDate) {
            return [selectedDate]
        }
        return []
    }

    private var exclusionTitle: String {
        let count = selectionToToggle.count
        let allExcluded = selectionToToggle.allSatisfy { excludedDates.contains($0) }
        if count == 1 {
            return allExcluded ? "Include this day" : "Exclude this day"
        }
        return allExcluded ? "Include these days" : "Exclude these days"
    }

    private func select(_ date: LocalDate) {
        let flags = NSEvent.modifierFlags
        if flags.contains(.shift), let anchor = selectionAnchor ?? selectedDate {
            selectedDates = Set(days(from: anchor, through: date))
            commitCalendarSelection(date)
            return
        }
        if flags.contains(.command) {
            if selectedDates.contains(date) {
                selectedDates.remove(date)
            } else {
                selectedDates.insert(date)
            }
            let remaining = selectedDates.contains(date) ? date : selectedDates.sorted().last
            commitCalendarSelection(remaining)
            selectionAnchor = remaining
            return
        }
        if selectedDate == date, selectedDates == [date] {
            commitCalendarSelection(nil)
            selectedDates = []
            selectionAnchor = nil
            return
        }
        commitCalendarSelection(date)
        selectedDates = [date]
        selectionAnchor = date
    }

    private func commitCalendarSelection(_ date: LocalDate?) {
        if selectedDate != date {
            applyingCalendarSelection = true
        }
        selectedDate = date
    }

    private func syncSelection(from date: LocalDate?) {
        guard let date else {
            if selectedDates.count <= 1 {
                selectedDates = []
                selectionAnchor = nil
            }
            return
        }
        if !selectedDates.contains(date) {
            selectedDates = [date]
            selectionAnchor = date
        }
    }

    private func days(from first: LocalDate, through last: LocalDate) -> [LocalDate] {
        let start = min(first, last)
        let end = max(first, last)
        let available = presenter.availableDates
        guard let count = start.inclusiveDayCount(through: end, calendar: calendar), count > 0 else {
            return available.contains(start) ? [start] : []
        }
        return (0 ..< count).compactMap { start.adding(days: $0, calendar: calendar) }
            .filter { available.contains($0) }
    }

    private func toggleExclusion() async {
        let selection = selectionToToggle
        guard !selection.isEmpty else { return }
        var next = excludedDates
        if selection.allSatisfy({ excludedDates.contains($0) }) {
            next.subtract(selection)
        } else {
            next.formUnion(selection)
        }
        isSaving = true
        await model.updateExcludedDates(quotaID: quotaID, dates: next)
        isSaving = false
    }

    private func include(_ date: LocalDate) async {
        var next = excludedDates
        next.remove(date)
        isSaving = true
        await model.updateExcludedDates(quotaID: quotaID, dates: next)
        isSaving = false
    }
}
