import Core
import Platform
import SwiftUI

/// Measured days as solid columns: a track for the day's share, a fill for used.
struct UsageHistorySection: View {
    let history: UsageHistoryPresentation
    @Binding var selectedDate: LocalDate?
    @Binding var selectedDates: Set<LocalDate>

    private let formatter = PercentageFormatter()

    var body: some View {
        SectionCard("Usage") {
            if history.bars.isEmpty {
                Caption(text: "No measured days yet.")
            } else {
                VStack(alignment: .leading, spacing: LayoutMetrics.rowSpacing) {
                    legend
                    chart
                    detail
                    caption
                }
            }
        }
    }

    private var legend: some View {
        HStack(spacing: LayoutMetrics.rowSpacing) {
            legendSwatch(
                color: Color.secondary.opacity(0.35),
                label: "Day's share"
            )
            legendSwatch(
                color: Color.accentColor.opacity(0.85),
                label: "Used"
            )
        }
        .font(.system(size: LayoutMetrics.footnoteSize))
        .foregroundStyle(.secondary)
    }

    private func legendSwatch(color: Color, label: String) -> some View {
        HStack(spacing: LayoutMetrics.lineSpacing) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(color)
                .frame(
                    width: LayoutMetrics.unit * 3,
                    height: LayoutMetrics.unit * 3
                )
            Text(label)
        }
    }

    private var chart: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: LayoutMetrics.usageHistoryBarSpacing) {
                ForEach(history.bars) { bar in
                    Button {
                        selectedDates = [bar.date]
                        selectedDate = bar.date
                    } label: {
                        column(for: bar)
                    }
                    .buttonStyle(.plain)
                    .help(figures(for: bar))
                }
            }
            .padding(.vertical, LayoutMetrics.lineSpacing)
        }
    }

    private func column(for bar: UsageHistoryPresentation.UsageHistoryBar) -> some View {
        let selected = selectedDate == bar.date
        return VStack(spacing: LayoutMetrics.lineSpacing) {
            columnStack(for: bar, selected: selected)
            Text("\(bar.date.day)")
                .font(
                    .system(
                        size: LayoutMetrics.footnoteSize,
                        weight: selected ? .semibold : .regular
                    )
                )
                .foregroundStyle(selected ? .primary : .secondary)
                .monospacedDigit()
                .frame(width: LayoutMetrics.usageHistoryColumnWidth)
        }
        .frame(width: LayoutMetrics.usageHistoryColumnWidth)
        .contentShape(Rectangle())
    }

    private func columnStack(
        for bar: UsageHistoryPresentation.UsageHistoryBar,
        selected: Bool
    ) -> some View {
        let usedHeight = drawnHeight(bar.used)
        let plannedHeight = bar.plannedPercentage.map(drawnHeight) ?? usedHeight
        return ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.secondary.opacity(selected ? 0.35 : 0.22))
                .frame(
                    width: LayoutMetrics.usageHistoryBarWidth,
                    height: max(usedHeight, plannedHeight)
                )
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(fill(for: bar, selected: selected))
                .frame(
                    width: LayoutMetrics.usageHistoryBarWidth,
                    height: usedHeight
                )
            // Over plan the fill covers the track, so the day's share is drawn
            // as a line across the fill to keep the boundary visible.
            if bar.isOverPlan, bar.plannedPercentage != nil {
                Rectangle()
                    .fill(Color.primary.opacity(0.7))
                    .frame(width: LayoutMetrics.usageHistoryBarWidth + 4, height: 1.5)
                    .offset(y: -(plannedHeight - 0.75))
            }
        }
        .frame(
            width: LayoutMetrics.usageHistoryColumnWidth,
            height: LayoutMetrics.usageHistoryChartHeight,
            alignment: .bottom
        )
        .background {
            RoundedRectangle(cornerRadius: LayoutMetrics.unit, style: .continuous)
                .fill(selected ? Color.accentColor.opacity(0.12) : Color.clear)
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var detail: some View {
        if let selected = selectedDate,
           let bar = history.bars.first(where: { $0.date == selected })
        {
            Text("\(bar.date.description) · \(figures(for: bar))")
                .font(.system(size: LayoutMetrics.footnoteSize).monospacedDigit())
                .foregroundStyle(bar.isOverPlan ? Color.orange : .secondary)
        } else {
            Text("Select a day")
                .font(.system(size: LayoutMetrics.footnoteSize))
                .foregroundStyle(.tertiary)
        }
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: LayoutMetrics.lineSpacing) {
            if let average = history.averagePercentage {
                Caption(
                    text: """
                    \(history.averageIsLowerBound ? "At least " : "")\
                    \(formatter.string(average)) a day · \
                    \(history.measuredDayCount) measured
                    """
                )
            }
            if history.unmeasuredDayCount > 0, let since = history.watchingSince {
                Caption(text: "Watching since \(since.description)")
            }
        }
    }

    private func drawnHeight(_ value: Double) -> CGFloat {
        guard history.scaleMaximum > 0 else {
            return LayoutMetrics.usageHistoryBarMinimumHeight
        }
        let proportional = LayoutMetrics.usageHistoryChartHeight * (value / history.scaleMaximum)
        return max(LayoutMetrics.usageHistoryBarMinimumHeight, proportional)
    }

    private func fill(
        for bar: UsageHistoryPresentation.UsageHistoryBar,
        selected: Bool
    ) -> Color {
        if bar.isOverPlan {
            return .orange
        }
        if bar.isFloor {
            return .orange.opacity(0.75)
        }
        return Color.accentColor.opacity(selected ? 1 : 0.85)
    }

    private func figures(for bar: UsageHistoryPresentation.UsageHistoryBar) -> String {
        let used = (bar.isFloor ? "At least " : "") + formatter.string(bar.used)
        if let planned = bar.plannedPercentage {
            return "\(used) / \(formatter.string(planned))"
        }
        return used
    }
}
