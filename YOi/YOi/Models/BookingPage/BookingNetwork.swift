enum BookingNetwork: String, CaseIterable, Identifiable {
    case instagram
    case telegram
    case facebook
    case whatsapp
    case viber

    var id: Self { self }

    var isPhone: Bool {
        switch self {
        case .instagram, .telegram, .facebook: false
        case .whatsapp, .viber: true
        }
    }
}
