import SwiftUI

struct MonthTableRow: View {
    let day: MonthTableDay
    let columnCount: Int
    let onOpenSlot: (SlotItem) -> Void
    let onOpenPlan: (PlanItem) -> Void
    let onOpenDay: (String) -> Void

    var body: some View {
        HStack(spacing: 0) {
            MonthTableDateCell(day: day)
                .onTapGesture { onOpenDay(day.id) }
                .pinnedToLeadingEdge()
                .zIndex(1)

            ForEach(day.items) { item in
                MonthTableCell(item: item)
                    .onTapGesture { open(item) }
            }

            ForEach(day.items.count..<columnCount, id: \.self) { _ in
                Color.clear
                    .frame(width: ScheduleMetrics.Size.monthCellWidth)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            MonthTableDivider(axis: .horizontal)
        }
    }

    private func open(_ item: ScheduleItem) {
        switch item {
        case .slot(let slot): onOpenSlot(slot)
        case .plan(let plan): onOpenPlan(plan)
        case .externalEvent, .allDayEvent: break
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        ForEach(SchedulePreviewData.monthTableAroundToday) { day in
            MonthTableRow(
                day: day,
                columnCount: SchedulePreviewData.monthTable.columnCount,
                onOpenSlot: { _ in },
                onOpenPlan: { _ in },
                onOpenDay: { _ in }
            )
        }
    }
    .background(Color.background)
}
#endif
