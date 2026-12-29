import SwiftUI

private struct ScheduleRowSpan: View {
    let startText: String?
    let end: LocalizedStringKey

    var body: some View {
        ZStack(alignment: .leading) {
            ScheduleRowTime(text: "")

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
                if let startText {
                    Text(verbatim: startText)
                        .font(.elmsSans(.regular, ScheduleMetrics.Size.rowTime))
                        .foregroundStyle(Color.ink)
                }

                Text(end)
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                    .foregroundStyle(Color.textSecondary)
            }
            .fixedSize()
        }
    }
}

struct ScheduleLightRow<Icon: View>: View {
    let startText: String?
    let end: LocalizedStringKey
    let title: String
    var note: String?
    let isPast: Bool
    @ViewBuilder let icon: Icon

    var body: some View {
        HStack(spacing: 0) {
            ScheduleRowSpan(startText: startText, end: end)

            icon
                .font(.elmsSans(.medium, ScheduleMetrics.Size.lightRowIcon))
                .frame(width: ScheduleMetrics.Size.lightRowIconColumn, alignment: .leading)

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.rowLineSpacing) {
                Text(verbatim: title)
                    .font(.elmsSans(.medium, ScheduleMetrics.Size.rowName))
                    .foregroundStyle(Color.ink)

                if let note {
                    Text(verbatim: note)
                        .font(.elmsSans(.regular, ScheduleMetrics.Size.rowService))
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .padding(.horizontal, ScheduleMetrics.Spacing.rowHorizontalPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.lightRowHeight)
        .opacity(isPast ? ScheduleMetrics.Size.pastOpacity : 1)
    }
}

#if DEBUG
#Preview {
    ScheduleLightRow(
        startText: "12:15",
        end: "schedule.plan.until \("13:00")",
        title: "Обід з дуже довгою назвою, яка не вміщається",
        note: "Сім'я · Google Календар",
        isPast: false
    ) {
        Text(verbatim: "🍽️")
    }
    .padding()
    .background(Color.background)
}
#endif
