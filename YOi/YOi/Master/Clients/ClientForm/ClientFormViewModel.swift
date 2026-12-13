import Foundation
import Observation

@MainActor
@Observable
final class ClientFormViewModel: Identifiable {
    var fields: ClientFormFields

    private(set) var isSaving = false
    private(set) var savedClient: Client?
    private var hasSubmitted = false
    private var hasSaveFailed = false

    private let original: Client?
    private let takenHandles: Set<ClientHandle>
    private let clientRepository: ClientRepository

    init(
        takenHandles: Set<ClientHandle>,
        phoneCountry: PhoneCountry,
        clientRepository: ClientRepository
    ) {
        original = nil
        fields = ClientFormFields(country: phoneCountry)
        self.takenHandles = takenHandles
        self.clientRepository = clientRepository
    }

    init(
        editing client: Client,
        fallbackCountry: PhoneCountry,
        takenHandles: Set<ClientHandle>,
        clientRepository: ClientRepository
    ) {
        var otherHandles = takenHandles

        if let handle = client.handle {
            otherHandles.remove(handle.normalized)
        }

        original = client
        fields = ClientFormFields(client: client, fallbackCountry: fallbackCountry)
        self.takenHandles = otherHandles
        self.clientRepository = clientRepository
    }

    var mode: ClientFormMode {
        original == nil ? .add : .edit
    }

    var errors: ClientFormErrors {
        ClientFormErrors(
            name: hasSubmitted ? nameError : nil,
            handle: handleError,
            phone: hasSubmitted ? phoneError : nil,
            save: hasSaveFailed ? .saveFailed : nil
        )
    }

    func applyMasks() {
        let handle = Client.normalizedHandle(fields.handle, network: fields.network)
        let phone = PhoneFormat.grouped(nationalPhone, country: fields.country)

        if fields.handle != handle {
            fields.handle = handle
        }

        if fields.phone != phone {
            fields.phone = phone
        }
    }

    func submit() async -> Bool {
        guard isSaving == false else { return false }

        hasSubmitted = true
        hasSaveFailed = false

        guard let client = makeClient() else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            if original == nil {
                var saved = client
                saved.id = try await clientRepository.add(client)
                savedClient = saved
            } else {
                try await clientRepository.update(client)
            }
            return true
        } catch {
            hasSaveFailed = true
            return false
        }
    }

    func delete() async -> Bool {
        guard isSaving == false, let id = original?.id else { return false }

        hasSaveFailed = false
        isSaving = true
        defer { isSaving = false }

        do {
            try await clientRepository.delete(id: id)
            return true
        } catch {
            hasSaveFailed = true
            return false
        }
    }

    private var handle: String? {
        Self.nonEmpty(Client.normalizedHandle(fields.handle, network: fields.network))
    }

    private var name: String? {
        Self.nonEmpty(fields.name.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private var nationalPhone: String {
        PhoneFormat.national(from: fields.phone, country: fields.country)
    }

    private var nameError: ClientFormError? {
        handle == nil && name == nil ? .missingNameOrHandle : nil
    }

    private var handleError: ClientFormError? {
        guard let handle else { return nil }

        return takenHandles.contains(ClientHandle(network: fields.network, value: handle)) ? .duplicateHandle : nil
    }

    private var phoneError: ClientFormError? {
        if nationalPhone.isEmpty {
            selectedMessengers.isEmpty ? nil : .missingPhoneForMessengers
        } else if PhoneFormat.isComplete(nationalPhone, country: fields.country) {
            nil
        } else {
            .incompletePhone
        }
    }

    private func makeClient() -> Client? {
        guard nameError == nil, handleError == nil, phoneError == nil else { return nil }

        var client = original ?? Client(
            id: nil,
            name: nil,
            instagram: nil,
            phone: nil,
            createdAt: .now
        )
        client.name = name
        client.instagram = fields.network == .instagram ? handle : nil
        client.telegram = fields.network == .telegram ? handle : nil
        client.messengers = storedMessengers
        client.phone = PhoneFormat.stored(national: nationalPhone, country: fields.country)

        return client
    }

    private var selectedMessengers: [ClientMessenger] {
        fields.offeredMessengers.filter(fields.messengers.contains)
    }

    private var storedMessengers: [String]? {
        selectedMessengers.isEmpty ? nil : selectedMessengers.map(\.rawValue)
    }

    private static func nonEmpty(_ text: String) -> String? {
        text.isEmpty ? nil : text
    }
}
