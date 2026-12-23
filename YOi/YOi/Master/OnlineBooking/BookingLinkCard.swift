import SwiftUI

struct BookingLinkCard: View {
    let link: URL
    let onCopy: (URL) -> Void

    var body: some View {
        HStack(spacing: OnlineBookingMetrics.Spacing.rowSpacing) {
            Text(verbatim: (link.host() ?? "") + link.path())
                .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer(minLength: 0)

            RoundIconButton(
                systemImage: "doc.on.doc",
                accessibilityLabel: "onlineBooking.action.copy",
                action: copy
            )

            ShareLink(item: link) {
                RoundIconLabel(systemImage: "square.and.arrow.up", size: .regular)
            }
            .buttonStyle(.plain)
        }
        .cardSurface(
            padding: OnlineBookingMetrics.Spacing.cardPadding,
            cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius
        )
    }

    private func copy() {
        onCopy(link)
    }
}

#if DEBUG
#Preview {
    BookingLinkCard(link: AppLinks.bookingPage(slug: "anna.studio"), onCopy: { _ in })
        .padding()
        .background(Color.background)
}
#endif
