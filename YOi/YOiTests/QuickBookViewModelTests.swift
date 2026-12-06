import Foundation
import Testing
@testable import YOi

@MainActor
struct QuickBookViewModelTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func regularBookingStartsFromTheDayWithoutATime() throws {
        let viewModel = makeViewModel()
        viewModel.choice.text = "мама"
        viewModel.time = ClockTime(minutesOfDay: 9 * 60 + 30)

        viewModel.startRegularBooking()

        let regular = try #require(viewModel.regularBooking)

        #expect(regular.subtitle == "мама")
        #expect(regular.days.selected == ["2026-12-07"])
        #expect(regular.times.contains { $0.isSelected } == false)
        #expect(regular.times.contains { $0.id == "09:30" } == false)
        #expect(regular.canBook == false)
    }

    @Test func regularBookingNeedsAGuest() {
        let viewModel = makeViewModel()

        viewModel.startRegularBooking()

        #expect(viewModel.regularBooking == nil)
    }

    @Test func backDropsTheStepAndKeepsTheText() {
        let viewModel = makeViewModel()
        viewModel.choice.text = "мама"
        viewModel.startRegularBooking()

        viewModel.stopRegularBooking()

        #expect(viewModel.regularBooking == nil)
        #expect(viewModel.choice.text == "мама")
    }

    @Test func bookWritesOneBookedWindow() throws {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(slotRepository: repository)
        viewModel.choice.text = "мама"
        viewModel.time = ClockTime(minutesOfDay: 10 * 60)

        let notice = viewModel.book()

        let slot = try #require(repository.slots.first)

        #expect(repository.slots.count == 1)
        #expect(slot.date == "2026-12-07")
        #expect(slot.time == "10:00")
        #expect(slot.note == "мама")
        #expect(notice == AddedNotice(kind: .booking, outcome: .saved(dates: ["2026-12-07"])))
    }

    private func makeViewModel(slotRepository: FakeSlotRepository = FakeSlotRepository()) -> QuickBookViewModel {
        QuickBookViewModel(
            day: TestDate.make(2026, 12, 7),
            context: BookingContext(
                slots: [],
                plans: [],
                directory: ClientDirectory(clients: [], isLoaded: true)
            ),
            services: [],
            now: now,
            slotRepository: slotRepository,
            clientRepository: FakeClientRepository(),
            serviceRepository: FakeServiceRepository(),
            toastCenter: ToastCenter()
        )
    }
}
