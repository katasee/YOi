import SwiftUI

struct BookingToggleCard: View {
    @Binding var isEnabled: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            Toggle(isOn: $isEnabled) {
                Text("onlineBooking.toggle")
                    .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                    .foregroundStyle(Color.ink)
            }
            .tint(Color.primaryFill)
            .frame(minHeight: OnlineBookingMetrics.Size.rowMinHeight)
            .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
            .padding(.vertical, OnlineBookingMetrics.Spacing.toggleVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius)

            BookingFootnote(textKey: "onlineBooking.toggle.footer")
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var isEnabled = true

    BookingToggleCard(isEnabled: $isEnabled)
        .padding()
        .background(Color.background)
}
#endif
