import SwiftUI

struct SampleBooking: Identifiable {
    let time: String
    let client: LocalizedStringKey
    let service: LocalizedStringKey
    let price: Int

    var id: String { time }
}

struct SampleBookingRow: View {
    let booking: SampleBooking
    let currency: Currency

    var body: some View {
        HStack(spacing: 0) {
            SampleTime(time: booking.time)

            VStack(alignment: .leading, spacing: 0) {
                Text(booking.client)
                    .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))

                Text(booking.service)
                    .font(.elmsSans(.regular, SamplePreviewMetrics.serviceFont))
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            Text(ServiceFormat.price(booking.price, currency: currency))
                .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))
        }
        .padding(.horizontal, SamplePreviewMetrics.rowPadding)
        .frame(height: SamplePreviewMetrics.bookingHeight)
        .cardSurface(padding: 0, cornerRadius: SamplePreviewMetrics.rowCornerRadius)
    }
}

#if DEBUG
#Preview {
    SampleBookingRow(
        booking: SampleBooking(
            time: "10:00",
            client: "setup.sample.client1",
            service: "setup.sample.service1",
            price: 120
        ),
        currency: .pln
    )
    .foregroundStyle(Color.ink)
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
