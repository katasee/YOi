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

    private func makeViewModel() -> QuickBookViewModel {
        QuickBookViewModel(
            day: TestDate.make(2026, 12, 7),
            slots: [],
            plans: [],
            clients: [],
            services: [],
            now: now,
            slotRepository: FakeSlotRepository(),
            clientRepository: FakeClientRepository(),
            serviceRepository: FakeServiceRepository(),
            toastCenter: ToastCenter()
        )
    }
}
