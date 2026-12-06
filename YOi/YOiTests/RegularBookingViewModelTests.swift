import Foundation
import Testing
@testable import YOi

@MainActor
struct RegularBookingViewModelTests {
    private let day = TestDate.make(2026, 12, 7)

    @Test func preselectsPopupDayAndTime() throws {
        let viewModel = makeViewModel(time: "09:00")
        let item = try #require(viewModel.times.first { $0.id == "09:00" })

        #expect(viewModel.days.selected == ["2026-12-07"])
        #expect(item.isSelected)
        #expect(item.isCustom == false)
        #expect(viewModel.bookingCount == 1)
        #expect(viewModel.canBook)
    }

    @Test func offGridTimeBecomesSelectedCustomChip() throws {
        let viewModel = makeViewModel(time: "09:30")
        let item = try #require(viewModel.times.first { $0.id == "09:30" })

        #expect(item.isSelected)
        #expect(item.isCustom)
    }

    @Test func noTimeSelectsOnlyTheDay() {
        let viewModel = makeViewModel(time: nil)

        #expect(viewModel.days.selected == ["2026-12-07"])
        #expect(viewModel.times.contains { $0.isSelected } == false)
        #expect(viewModel.bookingCount == 0)
    }

    @Test func weekdayAndSecondHourMultiply() {
        let viewModel = makeViewModel(time: "09:00")

        viewModel.days.toggleWeekday(MonthGrid.column(of: day))
        viewModel.toggleTime("18:00")

        #expect(viewModel.days.selected == ["2026-12-07", "2026-12-14", "2026-12-21", "2026-12-28"])
        #expect(viewModel.bookingCount == 8)
    }

    @Test func pastPreselectionCountsNothing() {
        let viewModel = makeViewModel(time: "09:00", now: TestDate.make(2026, 12, 7, 10))

        #expect(viewModel.bookingCount == 0)
        #expect(viewModel.canBook == false)
    }

    @Test func nextMonthClearsDays() {
        let viewModel = makeViewModel(time: "09:00")

        viewModel.days.showNext()

        #expect(viewModel.bookingCount == 0)
    }

    @Test func subtitleWithService() {
        let viewModel = makeViewModel(time: "09:00", guestName: "Аня Коваль", serviceName: "Персональне")

        #expect(viewModel.subtitle == "Аня Коваль · Персональне")
    }

    @Test func subtitleWithoutService() {
        let viewModel = makeViewModel(time: "09:00", guestName: "мама", serviceName: nil)

        #expect(viewModel.subtitle == "мама")
    }

    private func makeViewModel(
        time: String?,
        guestName: String = "Аня Коваль",
        serviceName: String? = "Персональне",
        now: Date = TestDate.make(2026, 12, 6, 12)
    ) -> RegularBookingViewModel {
        RegularBookingViewModel(
            day: day,
            time: time,
            booking: SlotBooking(
                guest: .note(guestName),
                service: serviceName.map { Service(id: "personal", name: $0, price: 300) }
            ),
            guestName: guestName,
            context: BookingContext(
                slots: [],
                plans: [],
                directory: ClientDirectory(clients: [], isLoaded: true)
            ),
            now: now,
            slotRepository: FakeSlotRepository()
        )
    }
}
