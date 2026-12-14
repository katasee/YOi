import SwiftUI

struct MonthTableCell: View {
    let item: ScheduleItem

    var body: some View {
        content
            .padding(ScheduleMetrics.Spacing.monthCellInnerPadding)
            .frame(
                maxWidth: .infinity,
                minHeight: ScheduleMetrics.Size.monthCellMinHeight,
                maxHeight: .infinity,
                alignment: .topLeading
            )
            .background { surface }
            .contentShape(.rect(cornerRadius: ScheduleMetrics.Size.monthCellCornerRadius))
            .opacity(isPast ? ScheduleMetrics.Size.pastOpacity : 1)
            .padding(.horizontal, ScheduleMetrics.Spacing.monthCellHorizontalPadding)
            .padding(.vertical, ScheduleMetrics.Spacing.monthCellVerticalPadding)
            .frame(width: ScheduleMetrics.Size.monthCellWidth)
            .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var content: some View {
        switch item {
        case .slot(let slot):
            if let booking = slot.booking {
                booked(slot, booking: booking)
            } else {
                free(slot)
            }
        case .plan(let plan):
            planContent(plan)
        case .externalEvent(let event):
            MonthTableEventContent(
                time: Text(verbatim: "\(event.timeText)–\(event.endText)"),
                title: event.title,
                color: event.color
            )
        case .allDayEvent(let event):
            MonthTableEventContent(
                time: Text("schedule.month.allDay"),
                title: event.title,
                color: event.color
            )
        }
    }

    private func booked(_ slot: SlotItem, booking: SlotBookingItem) -> some View {
        VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
            HStack(spacing: ScheduleMetrics.Spacing.monthCellCheckSpacing) {
                Text(verbatim: slot.timeText)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.monthCellTime))
                    .foregroundStyle(Color.ink)

                Image(systemName: "checkmark")
                    .font(.elmsSans(.bold, ScheduleMetrics.Size.monthCellCheck))
                    .foregroundStyle(Color.wine)
                    .accessibilityHidden(true)
            }

            name(booking.guestName)
        }
    }

    private func free(_ slot: SlotItem) -> some View {
        VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
            Text(verbatim: slot.timeText)
                .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellTime))
                .foregroundStyle(Color.textSecondary)

            Text("schedule.month.free")
                .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellFree))
                .textCase(.uppercase)
                .tracking(ScheduleMetrics.Size.monthCellFreeTracking)
                .foregroundStyle(Color.textTertiary)
        }
    }

    private func planContent(_ plan: PlanItem) -> some View {
        VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
            Text(verbatim: "\(plan.timeText)–\(plan.endText)")
                .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellName))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(ScheduleMetrics.Size.monthCellTextScale)

            name(plan.title)
        }
    }

    private func name(_ text: String) -> some View {
        Text(verbatim: text)
            .font(.elmsSans(.medium, ScheduleMetrics.Size.monthCellName))
            .foregroundStyle(Color.ink)
            .lineLimit(1)
            .truncationMode(.tail)
    }

    @ViewBuilder
    private var surface: some View {
        let shape = RoundedRectangle(cornerRadius: ScheduleMetrics.Size.monthCellCornerRadius)

        switch item {
        case .slot(let slot) where slot.booking != nil:
            shape
                .fill(Color.wineSoft)
                .strokeBorder(conflictColor ?? .clear, lineWidth: ScheduleMetrics.Size.rowBorderWidth)
        case .slot:
            shape
                .strokeBorder(
                    conflictColor ?? .stroke,
                    style: StrokeStyle(
                        lineWidth: ScheduleMetrics.Size.rowBorderWidth,
                        dash: ScheduleMetrics.Size.rowDash
                    )
                )
        case .plan:
            shape
                .fill(Color.raised)
                .strokeBorder(Color.hairline)
        case .externalEvent, .allDayEvent:
            shape
                .fill(Color.background)
                .strokeBorder(Color.hairline, lineWidth: ScheduleMetrics.Size.rowBorderWidth)
        }
    }

    private var conflictColor: Color? {
        guard case .slot(let slot) = item else { return nil }

        return slot.conflict.map { ConflictMark($0).color }
    }

    private var isPast: Bool {
        switch item {
        case .slot(let slot): slot.isPast
        case .plan(let plan): plan.isPast
        case .externalEvent(let event): event.isPast
        case .allDayEvent(let event): event.isPast
        }
    }
}

#if DEBUG
#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: 0) {
            ForEach(SchedulePreviewData.monthTableBusiestDay.items) { item in
                MonthTableCell(item: item)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
    .background(Color.background)
}
#endif
