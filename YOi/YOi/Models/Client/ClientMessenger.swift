enum ClientMessenger: String, CaseIterable, Identifiable {
    case whatsapp
    case viber
    case telegram

    var id: Self { self }
}
