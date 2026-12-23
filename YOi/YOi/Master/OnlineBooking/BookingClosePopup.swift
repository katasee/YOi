import SwiftUI

struct BookingClosePopup: View {
    let onKeepOpen: () -> Void
    let onClose: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        PopupContainer(onDismiss: onDismiss) { dismiss in
            VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
                Text("onlineBooking.close.title")
                    .font(.elmsSans(.bold, 18))
                    .foregroundStyle(Color.ink)

                Text("onlineBooking.close.message")
                    .font(.elmsSans(.regular, 14))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack {
                PopupDismissButton(titleKey: "common.action.cancel", action: { keepOpen(then: dismiss) })

                Spacer()

                CapsuleButton(
                    titleKey: "onlineBooking.close.submit",
                    role: .destructive,
                    action: { close(then: dismiss) }
                )
            }
        }
    }

    private func keepOpen(then dismiss: () -> Void) {
        onKeepOpen()
        dismiss()
    }

    private func close(then dismiss: () -> Void) {
        onClose()
        dismiss()
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            BookingClosePopup(
                onKeepOpen: {},
                onClose: {},
                onDismiss: {}
            )
        }
}
#endif
