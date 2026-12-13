extension Client {
    var reachableMessengers: [ClientMessenger] {
        let stored = Set((messengers ?? []).compactMap(ClientMessenger.init(rawValue:)))

        return ClientMessenger.allCases.filter(stored.contains)
    }
}
