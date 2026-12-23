import SwiftUI

struct BookingNoServicesCard: View {
    let onAddService: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: OnlineBookingMetrics.Spacing.warningSpacing) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.warningIcon))
                .foregroundStyle(Color.warning)

            VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.warningSpacing) {
                Text("onlineBooking.noServices.title")
                    .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                    .foregroundStyle(Color.warning)

                Text("onlineBooking.noServices.message")
                    .font(.elmsSans(.regular, OnlineBookingMetrics.Size.footer))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Button("services.action.add", action: onAddService)
                    .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                    .foregroundStyle(Color.accentColor)
            }

            Spacer(minLength: 0)
        }
        .padding(OnlineBookingMetrics.Spacing.cardPadding)
        .background(Color.warningSoft, in: .rect(cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius))
    }
}

#if DEBUG
#Preview {
    BookingNoServicesCard(onAddService: {})
        .padding()
        .background(Color.background)
}
#endif
