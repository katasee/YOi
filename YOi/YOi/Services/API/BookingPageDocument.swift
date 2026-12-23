struct BookingPageDocument: Codable, Equatable {
    let isEnabled: Bool
    let slug: String
    let displayName: String
    let specialty: String?
    let about: String?
    let address: String?
    let socials: [String: String]?
    let timeZone: String

    init(page: BookingPage, timeZone: String) {
        isEnabled = page.isEnabled
        slug = page.slug
        displayName = page.displayName
        specialty = Self.filled(page.specialty)
        about = Self.filled(page.about)
        address = Self.filled(page.address)
        socials = Self.filled(page.socials)
        self.timeZone = timeZone
    }

    var page: BookingPage {
        BookingPage(
            isEnabled: isEnabled,
            slug: slug,
            displayName: displayName,
            specialty: specialty ?? "",
            about: about ?? "",
            address: address ?? "",
            socials: BookingNetwork.allCases.compactMap { network in
                socials?[network.rawValue].map { BookingSocial(network: network, contact: $0) }
            }
        )
    }

    private static func filled(_ text: String) -> String? {
        text.isEmpty ? nil : text
    }

    private static func filled(_ socials: [BookingSocial]) -> [String: String]? {
        guard socials.isEmpty == false else { return nil }

        return Dictionary(
            socials.map { ($0.network.rawValue, $0.contact) },
            uniquingKeysWith: { first, _ in first }
        )
    }
}
