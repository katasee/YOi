import SwiftUI

struct ScheduleRowTime: View {
    let text: String
    var isProminent = true

    private static let widestTimes = ["10:00", "12:00"].map(DateFormat.displayTime)

    var body: some View {
        ZStack(alignment: .leading) {
            ForEach(Self.widestTimes, id: \.self) { time in
                Text(verbatim: time)
                    .hidden()
            }

            Text(verbatim: text)
                .foregroundStyle(isProminent ? Color.ink : Color.textSecondary)
        }
        .font(.elmsSans(isProminent ? .semiBold : .regular, ScheduleMetrics.Size.rowTime))
        .fixedSize()
        .padding(.trailing, ScheduleMetrics.Spacing.rowTimeSpacing)
        .frame(minWidth: ScheduleMetrics.Size.rowTimeMinWidth, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading) {
        ForEach(["09:00", "11:11", "12:00"], id: \.self) { time in
            HStack(spacing: 0) {
                ScheduleRowTime(text: DateFormat.displayTime(time))

                Text(verbatim: "Anna")
            }
        }
    }
    .padding()
    .background(Color.card)
}
#endif
