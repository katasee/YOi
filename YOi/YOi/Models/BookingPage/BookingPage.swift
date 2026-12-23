import Foundation

struct BookingPage: Equatable {
    var isEnabled = false
    var slug = ""
    var displayName: String
    var specialty = ""
    var about = ""
    var address = ""
    var socials: [BookingSocial] = []

    var publicLink: URL? {
        isEnabled ? AppLinks.bookingPage(slug: slug) : nil
    }

    var cleaned: BookingPage {
        var page = self
        page.displayName = Self.trimmed(displayName)
        page.specialty = Self.trimmed(specialty)
        page.about = Self.trimmed(about)
        page.address = Self.trimmed(address)
        page.socials = socials
            .map { BookingSocial(network: $0.network, contact: Self.trimmed($0.contact)) }
            .filter { $0.contact.isEmpty == false }

        return page
    }

    func text(in field: BookingPageField) -> String? {
        switch field {
        case .slug: slug
        case .displayName: displayName
        case .specialty: specialty
        case .about: about
        case .address: address
        case .social(let network): socials.first { $0.network == network }?.contact
        }
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
