enum BookingPageField: Hashable {
    case slug
    case displayName
    case specialty
    case about
    case address
    case social(BookingNetwork)

    init?(serverName: String) {
        switch serverName {
        case "slug": self = .slug
        case "displayName": self = .displayName
        case "specialty": self = .specialty
        case "about": self = .about
        case "address": self = .address
        default:
            guard let network = BookingNetwork(rawValue: serverName) else { return nil }

            self = .social(network)
        }
    }
}
