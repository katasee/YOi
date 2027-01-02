import SwiftUI

struct SampleWeek: View {
    let days: [Date]
    let today: Date

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isToday = DateFormat.calendar.isDate(day, inSameDayAs: today)

                VStack(spacing: SamplePreviewMetrics.daySpacing) {
                    Text(verbatim: DateFormat.weekdayShort.string(from: day).capitalized)
                        .font(.elmsSans(.regular, SamplePreviewMetrics.weekdayFont))
                        .foregroundStyle(isToday ? Color.onPrimary : Color.textSecondary)

                    Text(verbatim: DateFormat.dayNumber.string(from: day))
                        .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))
                }
                .frame(maxWidth: .infinity, minHeight: SamplePreviewMetrics.dayHeight)
                .background {
                    if isToday {
                        RoundedRectangle(cornerRadius: SamplePreviewMetrics.dayCornerRadius)
                            .fill(Color.primaryFill)
                            .padding(.horizontal, SamplePreviewMetrics.dayInset)
                    }
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    SampleWeek(days: (0..<7).map { Date.now.addingTimeInterval(Double($0) * 86_400) }, today: .now)
        .foregroundStyle(Color.ink)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
