import SwiftUI

struct BookingReadyPopup: View {
    let link: URL
    let onCopied: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        PopupContainer(onDismiss: onDismiss) { dismiss in
            VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
                Text("onlineBooking.ready.title")
                    .font(.elmsSans(.bold, 18))
                    .foregroundStyle(Color.ink)

                Text("onlineBooking.ready.message")
                    .font(.elmsSans(.regular, 14))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            BookingLinkText(link: link)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface(
                    padding: OnlineBookingMetrics.Spacing.cardPadding,
                    cornerRadius: OnlineBookingMetrics.Size.linkCornerRadius
                )

            HStack {
                PopupDismissButton(titleKey: "common.action.close", action: dismiss)

                Spacer()

                CapsuleButton(
                    titleKey: "onlineBooking.ready.copy",
                    role: .primary,
                    systemImage: "doc.on.doc",
                    action: { copy(then: dismiss) }
                )
            }
        }
    }

    private func copy(then dismiss: () -> Void) {
        UIPasteboard.general.string = link.absoluteString
        onCopied()
        dismiss()
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            BookingReadyPopup(
                link: AppLinks.bookingPage(slug: "anna.studio"),
                onCopied: {},
                onDismiss: {}
            )
        }
}
#endif
