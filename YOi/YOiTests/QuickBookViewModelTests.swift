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

    @Test func takenTimeBlocksWithoutReplace() {
        let booked = Slot(
            id: "2026-12-07_1000",
            date: "2026-12-07",
            time: "10:00",
            clientId: "a"
        )
        let viewModel = makeViewModel(slots: [booked])
        viewModel.choice.text = "мама"
        viewModel.time = ClockTime(minutesOfDay: 10 * 60)

        #expect(overlapId(viewModel.notice) == "taken")
        #expect(viewModel.canBook == false)
        #expect(viewModel.replacement == nil)
        #expect(viewModel.bookReplacing() == nil)
    }

    @Test func overlapOffersReplace() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(plans: [plan("09:30", "11:00")], slotRepository: repository)
        viewModel.choice.text = "мама"
        viewModel.time = ClockTime(minutesOfDay: 10 * 60)

        #expect(viewModel.canBook == false)
        #expect(viewModel.replacement != nil)
        #expect(viewModel.bookReplacing() == AddedNotice(kind: .booking, outcome: .saved(dates: ["2026-12-07"])))
        #expect(repository.slots.first?.note == "мама")
    }

    @Test func failedBookSaysFailed() {
        let repository = FakeSlotRepository()
        repository.failsWrites = true
        let viewModel = makeViewModel(slotRepository: repository)
        viewModel.choice.text = "мама"

        #expect(viewModel.book() == AddedNotice(kind: .booking, outcome: .failed))
        #expect(repository.slots.isEmpty)
    }

    @Test func noGuestBooksNothing() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(slotRepository: repository)

        #expect(viewModel.canBook == false)
        #expect(viewModel.book() == nil)
        #expect(repository.slots.isEmpty)
    }

    private func makeViewModel(
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        slotRepository: FakeSlotRepository = FakeSlotRepository()
    ) -> QuickBookViewModel {
        QuickBookViewModel(
            day: TestDate.make(2026, 12, 7),
            context: BookingContext(
                slots: slots,
                plans: plans,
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

    private func plan(_ start: String, _ end: String) -> PlanEvent {
        PlanEvent(
            id: "p",
            date: "2026-12-07",
            startTime: start,
            endTime: end,
            emoji: "🧘",
            name: "Йога"
        )
    }

    private func overlapId(_ notice: ConflictNotice?) -> String? {
        if case .overlap(let entry) = notice { entry.id } else { nil }
    }
}
