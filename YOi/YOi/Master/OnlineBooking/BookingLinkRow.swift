import SwiftUI

struct BookingLinkRow: View {
    let link: URL

    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?

    var body: some View {
        HStack(spacing: OnlineBookingMetrics.Spacing.rowSpacing) {
            BookingLinkText(link: link)

            Spacer(minLength: 0)

            RoundIconButton(
                systemImage: "doc.on.doc",
                accessibilityLabel: "onlineBooking.action.copy",
                action: copy
            )

            ShareLink(item: link) {
                RoundIconLabel(systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
        }
    }

    private func copy() {
        UIPasteboard.general.string = link.absoluteString
        toastCenter?.show(.linkCopied)
    }
}

#if DEBUG
#Preview {
    BookingLinkRow(link: AppLinks.bookingPage(slug: "anna.studio"))
        .padding()
        .background(Color.background)
}
#endif
