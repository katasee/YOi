import SwiftUI

struct MonthTableRow: View {
    let day: MonthTableDay
    let columnCount: Int

    var body: some View {
        HStack(spacing: 0) {
            MonthTableDateCell(day: day)
                .pinnedToLeadingEdge()
                .zIndex(1)

            ForEach(day.items) { item in
                MonthTableCell(item: item)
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
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        ForEach(SchedulePreviewData.monthTableAroundToday) { day in
            MonthTableRow(day: day, columnCount: SchedulePreviewData.monthTable.columnCount)
        }
    }
    .background(Color.background)
}
#endif
