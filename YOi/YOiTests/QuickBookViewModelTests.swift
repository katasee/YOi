import Foundation
import Testing
@testable import YOi

@MainActor
struct QuickBookViewModelTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func regularBookingStartsFromTheDayAndWheelTime() throws {
        let viewModel = makeViewModel()
        viewModel.choice.text = "мама"
        viewModel.time = ClockTime(minutesOfDay: 9 * 60 + 30)

        viewModel.startRegularBooking(now: now)

        let regular = try #require(viewModel.regularBooking)
        let time = try #require(regular.times.first { $0.id == "09:30" })

        #expect(regular.subtitle == "мама")
        #expect(regular.days.selected == ["2026-12-07"])
        #expect(time.isSelected)
        #expect(time.isCustom)
    }

    @Test func regularBookingNeedsAGuest() {
        let viewModel = makeViewModel()

        viewModel.startRegularBooking(now: now)

        #expect(viewModel.regularBooking == nil)
    }

    @Test func backDropsTheStepAndKeepsTheText() {
        let viewModel = makeViewModel()
        viewModel.choice.text = "мама"
        viewModel.startRegularBooking(now: now)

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
