import SwiftUI

struct BookingOffCard: View {
    let onEnable: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CabinetMetrics.Spacing.cardSpacing) {
            HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
                CabinetIcon(systemImage: "link", isActive: false)

                Text("onlineBooking.title")
                    .font(.elmsSans(.bold, CabinetMetrics.Size.bookingTitle))
                    .foregroundStyle(Color.ink)
            }

            Text("cabinet.booking.message")
                .font(.elmsSans(.regular, CabinetMetrics.Size.bookingMessage))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            CapsuleButton(
                titleKey: "cabinet.booking.enable",
                role: .primary,
                fillsWidth: true,
                action: onEnable
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(
            fill: .wineSoft,
            padding: CabinetMetrics.Spacing.cardPadding,
            cornerRadius: CabinetMetrics.Size.cardCornerRadius
        )
    }
}

#if DEBUG
#Preview {
    BookingOffCard(onEnable: {})
        .padding()
        .background(Color.background)
}
#endif
