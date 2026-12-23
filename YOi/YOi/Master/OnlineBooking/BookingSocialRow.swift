import SwiftUI

struct BookingSocialRow: View {
    @Binding var social: BookingSocial
    let onRemove: (BookingNetwork) -> Void

    var body: some View {
        let item = BookingNetworkItem(network: social.network)

        HStack(spacing: OnlineBookingMetrics.Spacing.rowSpacing) {
            Image(item.logo)
                .resizable()
                .frame(
                    width: OnlineBookingMetrics.Size.networkLogo,
                    height: OnlineBookingMetrics.Size.networkLogo
                )

            TextField(item.placeholderKey, text: $social.contact)
                .keyboardType(item.keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)

            Button("onlineBooking.action.removeSocial", systemImage: "xmark.circle.fill", action: remove)
                .labelStyle(.iconOnly)
                .font(.elmsSans(.regular, OnlineBookingMetrics.Size.removeIcon))
                .foregroundStyle(Color.textTertiary)
                .buttonStyle(.plain)
        }
        .inputFieldStyle()
    }

    private func remove() {
        onRemove(social.network)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var social = BookingSocial(network: .facebook, contact: "anna.studio")

    BookingSocialRow(social: $social, onRemove: { _ in })
        .padding()
        .background(Color.background)
}
#endif
