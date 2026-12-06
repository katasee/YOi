import SwiftUI

struct RegularBookingRow: View {
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            BookingActionLabel(titleKey: "schedule.regular.title", systemImage: "repeat")
        }
        .buttonStyle(.plain)
        .disabled(isEnabled == false)
        .opacity(isEnabled ? 1 : ScheduleMetrics.Size.disabledOpacity)
    }
}

#if DEBUG
#Preview {
    RegularBookingRow(isEnabled: true, action: {})
        .padding()
        .background(Color.card)
}
#endif
