import SwiftUI

private struct MonthTableWeekGap: View {
    var body: some View {
        Color.raised
            .frame(height: ScheduleMetrics.Size.monthWeekGap)
            .overlay(alignment: .top) {
                MonthTableDivider(axis: .horizontal)
            }
            .overlay(alignment: .bottom) {
                MonthTableDivider(axis: .horizontal)
            }
    }
}

struct MonthTableView: View {
    let table: MonthTable
    let scrollTargetDayId: String
    let onOpenSlot: (SlotItem) -> Void
    let onOpenPlan: (PlanItem) -> Void
    let onOpenDay: (String) -> Void

    @State private var viewportWidth: CGFloat = 0

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView([.horizontal, .vertical]) {
                VStack(spacing: 0) {
                    MonthTableHeaderRow(columnCount: table.columnCount)
                        .pinnedToTopEdge()
                        .zIndex(1)

                    ForEach(table.days) { day in
                        if day.startsWeek {
                            MonthTableWeekGap()
                        }

                        MonthTableRow(
                            day: day,
                            columnCount: table.columnCount,
                            onOpenSlot: onOpenSlot,
                            onOpenPlan: onOpenPlan,
                            onOpenDay: onOpenDay
                        )
                    }
                }
                .padding(.trailing, ScheduleMetrics.Spacing.horizontalPadding)
                .frame(width: max(viewportWidth, naturalWidth), alignment: .leading)
                .padding(.bottom, ScheduleMetrics.Spacing.contentBottomPadding)
            }
            .scrollIndicators(.hidden)
            .onChange(of: scrollTargetDayId, initial: true) {
                proxy.scrollTo(scrollTargetDayId, anchor: .topLeading)
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            viewportWidth = width
        }
    }

    private var naturalWidth: CGFloat {
        ScheduleMetrics.Size.monthDateColumnWidth
            + ScheduleMetrics.Spacing.horizontalPadding * 2
            + ScheduleMetrics.Size.monthCellWidth * CGFloat(table.columnCount)
    }
}

#if DEBUG
#Preview {
    MonthTableView(
        table: SchedulePreviewData.monthTable,
        scrollTargetDayId: SchedulePreviewData.monthTableAroundToday[0].id,
        onOpenSlot: { _ in },
        onOpenPlan: { _ in },
        onOpenDay: { _ in }
    )
    .background(Color.background)
}
#endif
