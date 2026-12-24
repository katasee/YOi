import SwiftUI

struct UnseenDot: View {
    var body: some View {
        Circle()
            .fill(Color.destructive)
            .frame(width: BookingNotificationsMetrics.Size.dot, height: BookingNotificationsMetrics.Size.dot)
    }
}

#if DEBUG
#Preview {
    UnseenDot()
        .padding()
        .background(Color.background)
}
#endif
