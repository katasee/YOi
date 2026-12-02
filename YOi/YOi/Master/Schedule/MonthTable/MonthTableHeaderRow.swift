import SwiftUI

struct MonthTableHeaderRow: View {
    let columnCount: Int

    var body: some View {
        HStack(spacing: 0) {
            corner
                .pinnedToLeadingEdge()
                .zIndex(1)

            ForEach(0..<columnCount, id: \.self) { index in
                Text(index + 1, format: .number)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.monthHeaderNumber))
                    .foregroundStyle(Color.textSecondary)
                    .padding(.leading, ScheduleMetrics.Spacing.monthHeaderNumberInset)
                    .frame(width: ScheduleMetrics.Size.monthCellWidth, alignment: .leading)
            }
        }
        .frame(height: ScheduleMetrics.Size.monthHeaderHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.background)
        .overlay(alignment: .bottom) {
            MonthTableDivider(axis: .horizontal)
        }
        .accessibilityHidden(true)
    }

    private var corner: some View {
        Color.background
            .frame(width: ScheduleMetrics.Size.monthDateColumnWidth + ScheduleMetrics.Spacing.horizontalPadding)
            .overlay(alignment: .trailing) {
                MonthTableDivider(axis: .vertical)
            }
    }
}

#if DEBUG
#Preview {
    MonthTableHeaderRow(columnCount: 4)
        .background(Color.background)
}
#endif
