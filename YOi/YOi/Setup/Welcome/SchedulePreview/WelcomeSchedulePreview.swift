import SwiftUI

struct WelcomeSchedulePreview: View {
    private let today: Date
    private let days: [Date]
    private let currency: Currency

    init(today: Date = .now, currency: Currency = .sample(for: .current)) {
        self.today = today
        self.currency = currency
        let start = DateFormat.calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        days = (0..<7).compactMap { DateFormat.calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        Color.clear
            .overlay(alignment: .top) {
                phone
            }
            .frame(maxWidth: WelcomeMetrics.Phone.width)
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .black, location: WelcomeMetrics.Phone.fadeStart),
                        .init(color: .clear, location: WelcomeMetrics.Phone.fadeEnd)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .allowsHitTesting(false)
    }

    private var phone: some View {
        screen
            .frame(width: WelcomeMetrics.Phone.screenWidth)
            .scaleEffect(WelcomeMetrics.Phone.scale, anchor: .topLeading)
            .frame(
                width: WelcomeMetrics.Phone.width - 2 * WelcomeMetrics.Phone.bezel,
                height: WelcomeMetrics.Phone.height - 2 * WelcomeMetrics.Phone.bezel,
                alignment: .topLeading
            )
            .background(Color.background)
            .clipShape(.rect(cornerRadius: WelcomeMetrics.Phone.screenCornerRadius))
            .padding(WelcomeMetrics.Phone.bezel)
            .background(SetupPalette.phoneFrame, in: .rect(cornerRadius: WelcomeMetrics.Phone.cornerRadius))
    }

    private var screen: some View {
        VStack(spacing: SamplePreviewMetrics.sectionSpacing) {
            SampleHeader(month: DateFormat.monthYear.string(from: today).capitalized)

            SampleModes()

            SampleWeek(days: days, today: today)

            VStack(spacing: SamplePreviewMetrics.rowSpacing) {
                SampleBookingRow(booking: Self.bookings[0], currency: currency)
                SampleWindowRow(time: "12:00")
                SampleBookingRow(booking: Self.bookings[1], currency: currency)
                SampleBookingRow(booking: Self.bookings[2], currency: currency)
                SampleWindowRow(time: "18:00")
            }
        }
        .foregroundStyle(Color.ink)
        .padding(.top, SamplePreviewMetrics.screenTop)
        .padding(.horizontal, SamplePreviewMetrics.screenPadding)
    }

    private static let bookings = [
        SampleBooking(
            time: "10:00",
            client: "setup.sample.client1",
            service: "setup.sample.service1",
            price: 120
        ),
        SampleBooking(
            time: "14:00",
            client: "setup.sample.client2",
            service: "setup.sample.service2",
            price: 340
        ),
        SampleBooking(
            time: "16:30",
            client: "setup.sample.client3",
            service: "setup.sample.service3",
            price: 90
        )
    ]
}

#if DEBUG
#Preview {
    WelcomeSchedulePreview()
        .frame(maxHeight: 414)
        .setupBackground(.welcome)
        .preferredColorScheme(.dark)
}
#endif
