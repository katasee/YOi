import Foundation
import Testing
@testable import YOi

@MainActor
struct BookClientViewModelTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func regularBookingStartsFromTheWindowWithPickedClientAndService() throws {
        let viewModel = makeViewModel()
        viewModel.choice.pick("anya")
        viewModel.choice.toggleService("boxing")

        viewModel.startRegularBooking(now: now)

        let regular = try #require(viewModel.regularBooking)
        let nine = try #require(regular.times.first { $0.id == "09:00" })

        #expect(regular.subtitle == "Аня · Бокс")
        #expect(regular.days.selected == ["2026-12-07"])
        #expect(nine.isSelected)
    }

    @Test func regularBookingTakesTypedNoteWithoutService() throws {
        let viewModel = makeViewModel()
        viewModel.choice.text = "  мама "

        viewModel.startRegularBooking(now: now)

        let regular = try #require(viewModel.regularBooking)

        #expect(regular.subtitle == "мама")
    }

    @Test func regularBookingNeedsAGuest() {
        let viewModel = makeViewModel()

        viewModel.startRegularBooking(now: now)

        #expect(viewModel.regularBooking == nil)
    }

    @Test func backDropsTheStepAndKeepsTheChoice() {
        let viewModel = makeViewModel()
        viewModel.choice.pick("anya")
        viewModel.startRegularBooking(now: now)

        viewModel.stopRegularBooking()

        #expect(viewModel.regularBooking == nil)
        #expect(viewModel.choice.selectedClientId == "anya")
    }

    private func makeViewModel() -> BookClientViewModel {
        let clients = [Client(id: "anya", name: "Аня", createdAt: now)]
        let services = [Service(id: "boxing", name: "Бокс", price: 300)]

        return BookClientViewModel(
            slot: Slot(id: "2026-12-07_0900", date: "2026-12-07", time: "09:00"),
            context: BookingContext(
                slots: [],
                plans: [],
                directory: ClientDirectory(clients: clients, isLoaded: true)
            ),
            services: services,
            slotRepository: FakeSlotRepository(),
            clientRepository: FakeClientRepository(clients: clients),
            serviceRepository: FakeServiceRepository(services: services),
            toastCenter: ToastCenter()
        )
    }
}
