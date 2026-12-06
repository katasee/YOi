import Foundation
import Observation

@MainActor
@Observable
final class ClientBookingChoice {
    var text = ""
    private(set) var selectedClientId: String?
    private var clients: [Client]
    private var serviceChoice: ServiceChoice

    private let clientRepository: ClientRepository
    private let serviceRepository: ServiceRepository
    private let toastCenter: ToastCenter

    init(
        clients: [Client],
        services: [Service],
        clientRepository: ClientRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter
    ) {
        self.clients = clients
        serviceChoice = ServiceChoice(services: services)
        self.clientRepository = clientRepository
        self.serviceRepository = serviceRepository
        self.toastCenter = toastCenter
    }

    var noteText: String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard selectedClientId == nil, trimmed.isEmpty == false else { return nil }

        return trimmed
    }

    var matches: [BookClientOption] {
        guard selectedClientId == nil else { return [] }

        return clients
            .bestMatches(for: text, limit: ClientPicker.maxOptions)
            .map { BookClientOption(client: $0, isSelected: false) }
    }

    var pickedClient: BookClientOption? {
        guard let client = clients.first(where: { $0.id == selectedClientId }) else { return nil }

        let item = ClientItem(client: client)
        let fromBase = String(localized: "schedule.book.guest.fromBase")

        return BookClientOption(
            id: item.id,
            title: item.title,
            subtitle: [fromBase, item.subtitle].compactMap { $0 }.joined(separator: " · "),
            initial: item.initial,
            isSelected: true
        )
    }

    var guest: SlotGuest? {
        if let selectedClientId {
            return .client(id: selectedClientId)
        }

        return noteText.map(SlotGuest.note)
    }

    var hasGuest: Bool {
        guest != nil
    }

    private var guestName: String? {
        pickedClient?.title ?? noteText
    }

    func makeRegularBooking(
        day: Date,
        time: String?,
        context: BookingContext,
        now: Date,
        slotRepository: SlotRepository
    ) -> RegularBookingViewModel? {
        guard let guest, let guestName else { return nil }

        return RegularBookingViewModel(
            day: day,
            time: time,
            booking: SlotBooking(guest: guest, service: selectedService),
            guestName: guestName,
            context: context,
            now: now,
            slotRepository: slotRepository
        )
    }

    var services: [ChoiceChip] {
        serviceChoice.chips
    }

    var selectedService: Service? {
        serviceChoice.selectedService
    }

    func pick(_ id: String) {
        selectedClientId = id
    }

    func clearClient() {
        selectedClientId = nil
    }

    func toggleService(_ id: String) {
        serviceChoice.toggle(id)
    }

    func moveService(_ id: String, to targetId: String) {
        serviceChoice.move(id, to: targetId)
    }

    func commitServiceOrder() {
        do {
            try serviceRepository.reorder(ids: serviceChoice.orderedIds)
        } catch {
            toastCenter.reportSaveFailure()
        }
    }

    func makeNewClientForm() -> ClientFormViewModel {
        ClientFormViewModel(
            takenHandles: clients.takenHandles,
            phoneCountry: clients.defaultPhoneCountry(region: Locale.current.region),
            clientRepository: clientRepository
        )
    }

    func select(newClient: Client) {
        guard let id = newClient.id else { return }

        clients.append(newClient)
        pick(id)
    }

    func makeNewServiceForm() -> ServiceFormViewModel {
        ServiceFormViewModel(mode: .add(position: serviceChoice.nextPosition), serviceRepository: serviceRepository)
    }

    func select(newService: Service) {
        serviceChoice.select(newService: newService)
    }
}
