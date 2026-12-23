import SwiftUI

struct BookingFootnote: View {
    let textKey: LocalizedStringKey
    var color: Color = .textSecondary

    var body: some View {
        Text(textKey)
            .font(.elmsSans(.regular, OnlineBookingMetrics.Size.footer))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
    }
}

#if DEBUG
#Preview {
    BookingFootnote(textKey: "onlineBooking.link.hint")
        .padding()
        .background(Color.background)
}
#endif
