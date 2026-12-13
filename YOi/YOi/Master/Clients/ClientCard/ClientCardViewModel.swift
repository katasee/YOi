import Foundation
import Observation

@MainActor
@Observable
final class ClientCardViewModel {
    private(set) var isDeleted = false
    private var client: Client?
    private var visitSlots: [Slot]?
    private var clientListenerFailed = false
    private var visitsListenerFailed = false

    private let clientId: String
    private let takenHandles: Set<ClientHandle>
    private let clientRepository: ClientRepository
    private let slotRepository: SlotRepository

    init(
        clientId: String,
        takenHandles: Set<ClientHandle>,
        clientRepository: ClientRepository,
        slotRepository: SlotRepository
    ) {
        self.clientId = clientId
        self.takenHandles = takenHandles
        self.clientRepository = clientRepository
        self.slotRepository = slotRepository
    }

    var hasFailed: Bool {
        clientListenerFailed || visitsListenerFailed
    }

    var card: ClientCard? {
        shownClient.map(ClientCard.init)
    }

    private var shownClient: Client? {
        hasFailed ? nil : client
    }

    func observeClient() async {
        do {
            for try await updatedClient in clientRepository.observeClient(id: clientId) {
                if let updatedClient {
                    client = updatedClient
                } else if client != nil {
                    isDeleted = true
                }
                clientListenerFailed = false
            }
        } catch {
            clientListenerFailed = true
        }
    }

    func visits(now: Date, currency: Currency) -> ClientVisits? {
        guard hasFailed == false else { return nil }

        return visitSlots.map {
            ClientVisits(
                slots: $0,
                now: now,
                currency: currency
            )
        }
    }

    func observeVisits() async {
        do {
            for try await slots in slotRepository.observeSlots() {
                visitSlots = slots.filter { $0.clientId == clientId }
                visitsListenerFailed = false
            }
        } catch {
            visitSlots = nil
            visitsListenerFailed = true
        }
    }

    func makeEditFormViewModel() -> ClientFormViewModel? {
        guard let client = shownClient else { return nil }

        return ClientFormViewModel(
            editing: client,
            fallbackCountry: .regional(Locale.current.region),
            takenHandles: takenHandles,
            clientRepository: clientRepository
        )
    }
}
