import SwiftUI

struct NotificationBell: View {
    let hasUnseen: Bool
    let action: () -> Void

    var body: some View {
        RoundIconButton(
            systemImage: "bell",
            accessibilityLabel: "notifications.title",
            action: action
        )
        .overlay(alignment: .topTrailing) {
            if hasUnseen {
                UnseenDot()
                    .padding(.top, BookingNotificationsMetrics.Spacing.bellDotTop)
                    .padding(.trailing, BookingNotificationsMetrics.Spacing.bellDotTrailing)
                    .allowsHitTesting(false)
            }
        }
    }
}

#if DEBUG
#Preview {
    NotificationBell(hasUnseen: true, action: {})
        .padding()
        .background(Color.background)
}
#endif
