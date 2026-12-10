import Foundation
import Observation

@MainActor
@Observable
final class BookClientViewModel: Identifiable {
    let id = UUID()
    let choice: ClientBookingChoice
    private(set) var regularBooking: RegularBookingViewModel?

    private let slot: Slot
    private let context: BookingContext
    private let slotRepository: SlotRepository
    private let toastCenter: ToastCenter

    init(
        slot: Slot,
        context: BookingContext,
        services: [Service],
        slotRepository: SlotRepository,
        clientRepository: ClientRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter
    ) {
        self.slot = slot
        self.context = context
        choice = ClientBookingChoice(
            clients: context.directory.clients,
            services: services,
            clientRepository: clientRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )
        self.slotRepository = slotRepository
        self.toastCenter = toastCenter
    }

    var subtitle: String {
        SlotWhen.text(for: slot)
    }

    var canBook: Bool {
        choice.hasGuest
    }

    func startRegularBooking(now: Date = .now) {
        guard let day = slot.startsAt else { return }

        regularBooking = choice.makeRegularBooking(
            day: day,
            time: slot.time,
            context: context,
            now: now,
            slotRepository: slotRepository
        )
    }

    func stopRegularBooking() {
        regularBooking = nil
    }

    func book() {
        guard let slotId = slot.id, let guest = choice.guest else { return }

        let booking = SlotBooking(guest: guest, service: choice.selectedService)

        do {
            try slotRepository.book(slotId: slotId, booking)
        } catch {
            toastCenter.reportSaveFailure()
        }
    }
}
