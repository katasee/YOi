import SwiftUI

struct FreeSlotRow: View {
    let item: SlotItem

    var body: some View {
        HStack(spacing: 0) {
            ScheduleRowTime(text: item.timeText)

            Text("schedule.slot.free")
                .font(.elmsSans(.medium, ScheduleMetrics.Size.rowName))
                .foregroundStyle(Color.textSecondary)

            Spacer(minLength: ScheduleMetrics.Spacing.rowTrailingSpacing)

            HStack(spacing: ScheduleMetrics.Spacing.rowTrailingSpacing) {
                if let mark {
                    ConflictGlyph(mark: mark)
                }

                Text("schedule.book.submit")
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowName))
                    .foregroundStyle(Color.wine)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.rowHeight)
        .overlay {
            RoundedRectangle(cornerRadius: ScheduleMetrics.Size.rowCornerRadius)
                .strokeBorder(
                    strokeColor,
                    style: StrokeStyle(
                        lineWidth: ScheduleMetrics.Size.rowBorderWidth,
                        dash: ScheduleMetrics.Size.rowDash
                    )
                )
        }
        .opacity(item.isPast ? ScheduleMetrics.Size.pastOpacity : 1)
        .background(Color.background, in: .rect(cornerRadius: ScheduleMetrics.Size.rowCornerRadius))
        .accessibilityElement(children: .combine)
    }

    private var mark: ConflictMark? {
        item.conflict.map(ConflictMark.init)
    }

    private var strokeColor: Color {
        if let mark {
            mark.color
        } else {
            .stroke
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
        ForEach(SchedulePreviewData.items) { item in
            FreeSlotRow(item: item)
        }
    }
    .padding()
    .background(Color.background)
}
#endif
