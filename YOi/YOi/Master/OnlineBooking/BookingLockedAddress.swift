import SwiftUI

struct BookingLockedAddress: View {
    let address: URL
    let isLive: Bool

    @Environment(\.openURL) private var openURL
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            SectionLabel(titleKey: "onlineBooking.section.savedLink")

            Group {
                if isLive {
                    BookingLinkRow(link: address)
                } else {
                    BookingLinkText(link: address)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .cardSurface(
                padding: OnlineBookingMetrics.Spacing.cardPadding,
                cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius
            )

            Button("onlineBooking.link.support", action: writeToSupport)
                .buttonStyle(.plain)
                .font(.elmsSans(.regular, OnlineBookingMetrics.Size.footer))
                .foregroundStyle(Color.accentColor)
                .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
                .frame(minHeight: OnlineBookingMetrics.Size.rowMinHeight)
                .contentShape(.rect)
        }
    }

    private func writeToSupport() {
        openURL.writeToSupport(toastCenter: toastCenter)
    }
}

#if DEBUG
#Preview {
    BookingLockedAddress(address: AppLinks.bookingPage(slug: "anna.studio"), isLive: true)
        .padding()
        .background(Color.background)
}
#endif
