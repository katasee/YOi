struct ClientFormFields: Equatable {
    var handle = ""
    var network = ClientNetwork.instagram
    var name = ""
    var phone = ""
    var messengers: Set<ClientMessenger> = []
    var country: PhoneCountry

    var offeredMessengers: [ClientMessenger] {
        guard phone.contains(where: \.isNumber) else { return [] }

        return ClientMessenger.allCases.filter { $0 != .telegram || network != .telegram }
    }

    mutating func toggle(_ messenger: ClientMessenger) {
        if messengers.remove(messenger) == nil {
            messengers.insert(messenger)
        }
    }
}

extension ClientFormFields {
    init(client: Client, fallbackCountry: PhoneCountry) {
        let parsed = PhoneFormat.parsed(client.phone)
        let country = parsed?.country ?? fallbackCountry
        let national = parsed?.national ?? PhoneFormat.national(from: client.phone ?? "", country: country)

        handle = client.handle?.value ?? ""
        network = client.handle?.network ?? .instagram
        name = client.name ?? ""
        phone = PhoneFormat.grouped(national, country: country)
        messengers = Set(client.reachableMessengers)
        self.country = country
    }
}
