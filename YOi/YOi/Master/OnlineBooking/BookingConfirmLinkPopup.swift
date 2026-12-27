import SwiftUI

struct BookingConfirmLinkPopup: View {
    let address: URL
    let onConfirm: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        PopupContainer(onDismiss: onDismiss) { dismiss in
            Text("onlineBooking.confirmLink.title")
                .font(.elmsSans(.bold, 18))
                .foregroundStyle(Color.ink)

            BookingLinkText(link: address, lineLimit: nil)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface(
                    padding: OnlineBookingMetrics.Spacing.cardPadding,
                    cornerRadius: OnlineBookingMetrics.Size.linkCornerRadius
                )

            Text("onlineBooking.confirmLink.message")
                .font(.elmsSans(.regular, 14))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                PopupDismissButton(titleKey: "common.action.cancel", action: dismiss)

                Spacer()

                CapsuleButton(
                    titleKey: "onlineBooking.action.save",
                    role: .primary,
                    action: { confirm(then: dismiss) }
                )
            }
        }
    }

    private func confirm(then dismiss: () -> Void) {
        onConfirm()
        dismiss()
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            BookingConfirmLinkPopup(
                address: AppLinks.bookingPage(slug: "anna.studio.manicure.kyiv.2026"),
                onConfirm: {},
                onDismiss: {}
            )
        }
}
#endif
