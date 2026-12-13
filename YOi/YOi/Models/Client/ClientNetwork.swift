enum ClientNetwork: String, CaseIterable, Identifiable {
    case instagram
    case telegram

    var id: Self { self }
}
