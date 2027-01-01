import SwiftUI

private enum Layout {
    static let monthFont: CGFloat = 24
    static let iconFont: CGFloat = 17
    static let rowFont: CGFloat = 16
    static let serviceFont: CGFloat = 14
    static let chevronFont: CGFloat = 13
    static let weekdayFont: CGFloat = 12
    static let screenTop: CGFloat = 26
    static let screenPadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 17
    static let headerSpacing: CGFloat = 12
    static let monthSpacing: CGFloat = 8
    static let icon: CGFloat = 43
    static let modesHeight: CGFloat = 45
    static let modesInset: CGFloat = 3
    static let dayHeight: CGFloat = 58
    static let daySpacing: CGFloat = 3
    static let dayInset: CGFloat = 3
    static let dayCornerRadius: CGFloat = 19
    static let rowSpacing: CGFloat = 9
    static let rowPadding: CGFloat = 18
    static let rowCornerRadius: CGFloat = 18
    static let bookingHeight: CGFloat = 66
    static let windowHeight: CGFloat = 51
    static let timeWidth: CGFloat = 72
    static let dashWidth: CGFloat = 1.5
    static let dash: [CGFloat] = [5, 4]
}

private struct SampleBooking: Identifiable {
    let time: String
    let client: LocalizedStringKey
    let service: LocalizedStringKey
    let price: Int

    var id: String { time }
}

private struct SampleBookingRow: View {
    let booking: SampleBooking
    let currency: Currency

    var body: some View {
        HStack(spacing: 0) {
            SampleTime(time: booking.time)

            VStack(alignment: .leading, spacing: 0) {
                Text(booking.client)
                    .font(.elmsSans(.semiBold, Layout.rowFont))

                Text(booking.service)
                    .font(.elmsSans(.regular, Layout.serviceFont))
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            Text(ServiceFormat.price(booking.price, currency: currency))
                .font(.elmsSans(.semiBold, Layout.rowFont))
        }
        .padding(.horizontal, Layout.rowPadding)
        .frame(height: Layout.bookingHeight)
        .cardSurface(padding: 0, cornerRadius: Layout.rowCornerRadius)
    }
}

private struct SampleWindowRow: View {
    let time: String

    var body: some View {
        HStack(spacing: 0) {
            SampleTime(time: time)

            Text("schedule.slot.free")
                .font(.elmsSans(.medium, Layout.rowFont))
                .foregroundStyle(Color.textSecondary)

            Spacer()

            Text("schedule.book.submit")
                .font(.elmsSans(.semiBold, Layout.rowFont))
                .foregroundStyle(Color.wine)
        }
        .padding(.horizontal, Layout.rowPadding)
        .frame(height: Layout.windowHeight)
        .overlay {
            RoundedRectangle(cornerRadius: Layout.rowCornerRadius)
                .strokeBorder(Color.stroke, style: StrokeStyle(lineWidth: Layout.dashWidth, dash: Layout.dash))
        }
    }
}

private struct SampleTime: View {
    let time: String

    var body: some View {
        Text(verbatim: time)
            .font(.elmsSans(.semiBold, Layout.rowFont))
            .frame(width: Layout.timeWidth, alignment: .leading)
    }
}

private struct SampleHeader: View {
    let month: String

    var body: some View {
        HStack(spacing: Layout.headerSpacing) {
            HStack(spacing: Layout.monthSpacing) {
                Text(verbatim: month)
                    .font(.elmsSans(.medium, Layout.monthFont))

                Image(systemName: "chevron.down")
                    .font(.elmsSans(.semiBold, Layout.chevronFont))
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer(minLength: 0)

            ForEach(["bell", "paperplane", "calendar.badge.plus"], id: \.self) { icon in
                Image(systemName: icon)
                    .font(.elmsSans(.medium, Layout.iconFont))
                    .frame(width: Layout.icon, height: Layout.icon)
                    .raisedSurface(.circle)
            }
        }
    }
}

private struct SampleModes: View {
    var body: some View {
        HStack(spacing: 0) {
            Text("schedule.mode.week")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .raisedSurface(.capsule)

            Text("schedule.mode.month")
                .foregroundStyle(Color.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .font(.elmsSans(.semiBold, Layout.rowFont))
        .padding(Layout.modesInset)
        .frame(height: Layout.modesHeight)
        .raisedSurface(.capsule)
    }
}

private struct SampleWeek: View {
    let days: [Date]
    let today: Date

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isToday = DateFormat.calendar.isDate(day, inSameDayAs: today)

                VStack(spacing: Layout.daySpacing) {
                    Text(verbatim: DateFormat.weekdayShort.string(from: day).capitalized)
                        .font(.elmsSans(.regular, Layout.weekdayFont))
                        .foregroundStyle(isToday ? Color.onPrimary : Color.textSecondary)

                    Text(verbatim: DateFormat.dayNumber.string(from: day))
                        .font(.elmsSans(.semiBold, Layout.rowFont))
                }
                .frame(maxWidth: .infinity, minHeight: Layout.dayHeight)
                .background {
                    if isToday {
                        RoundedRectangle(cornerRadius: Layout.dayCornerRadius)
                            .fill(Color.primaryFill)
                            .padding(.horizontal, Layout.dayInset)
                    }
                }
            }
        }
    }
}

struct WelcomeSchedulePreview: View {
    private let today: Date
    private let days: [Date]
    private let currency: Currency

    init(today: Date = .now, currency: Currency = .regional(Locale.current.region)) {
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
            .accessibilityHidden(true)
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
        VStack(spacing: Layout.sectionSpacing) {
            SampleHeader(month: DateFormat.monthYear.string(from: today).capitalized)

            SampleModes()

            SampleWeek(days: days, today: today)

            VStack(spacing: Layout.rowSpacing) {
                SampleBookingRow(booking: Self.bookings[0], currency: currency)
                SampleWindowRow(time: "12:00")
                SampleBookingRow(booking: Self.bookings[1], currency: currency)
                SampleBookingRow(booking: Self.bookings[2], currency: currency)
                SampleWindowRow(time: "18:00")
            }
        }
        .foregroundStyle(Color.ink)
        .padding(.top, Layout.screenTop)
        .padding(.horizontal, Layout.screenPadding)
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
