import SwiftUI

struct EntryTimeRow: View {
    @Binding var time: ClockTime?
    let onOpen: () -> Void

    @State private var isWheelShown = false

    private static let hours = 0...23
    private static let firstShown = ClockTime(minutesOfDay: 12 * 60)

    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggleWheel) {
                HStack(spacing: ReviewMetrics.Spacing.rowItems) {
                    Text("setup.entry.time")
                        .font(.elmsSans(.regular, ReviewMetrics.FontSize.formLabel))
                        .foregroundStyle(SetupPalette.note)

                    Spacer(minLength: 0)

                    value
                        .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formValue))

                    Image(systemName: "chevron.down")
                        .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.pencil))
                        .foregroundStyle(SetupPalette.note)
                        .rotationEffect(.degrees(isWheelShown ? 180 : 0))
                }
                .entryField()
            }
            .buttonStyle(.plain)

            if isWheelShown, let time = Binding($time) {
                TimeWheel(time: time, hours: Self.hours)
                    .transition(.opacity)
            }
        }
    }

    private var value: Text {
        if let time {
            Text(verbatim: DateFormat.displayTime(DateFormat.storageTime(minutesOfDay: time.minutesOfDay)))
                .foregroundStyle(Color.ink)
        } else {
            Text("setup.entry.time.choose")
                .foregroundStyle(SetupPalette.peach)
        }
    }

    private func toggleWheel() {
        onOpen()

        withAnimation(ReviewMetrics.change) {
            time = time ?? Self.firstShown
            isWheelShown.toggle()
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var time: ClockTime?

    EntryTimeRow(time: $time, onOpen: {})
        .padding()
        .background(Color.card)
        .preferredColorScheme(.dark)
}
#endif
