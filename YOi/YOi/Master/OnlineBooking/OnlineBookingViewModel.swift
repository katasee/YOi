import Foundation
import Observation

@MainActor
@Observable
final class OnlineBookingViewModel {
    var page: BookingPage

    private(set) var savedPage: BookingPage?

    let hasOfferedService: Bool

    init(
        displayName: String,
        savedPage: BookingPage? = nil,
        hasOfferedService: Bool = true
    ) {
        page = savedPage ?? BookingPage(displayName: displayName)
        self.savedPage = savedPage
        self.hasOfferedService = hasOfferedService
    }

    var slugProblem: BookingSlug.Problem? {
        guard page.slug.isEmpty == false || page.isEnabled else { return nil }

        return BookingSlug.problem(in: page.slug)
    }

    var canToggle: Bool {
        page.isEnabled || (hasOfferedService && BookingSlug.problem(in: page.slug) == nil)
    }

    var canSave: Bool {
        let cleaned = page.cleaned

        return cleaned != savedPage
            && cleaned.displayName.isEmpty == false
            && BookingSlug.problem(in: cleaned.slug) == nil
            && (cleaned.isEnabled == false || hasOfferedService)
    }

    var link: URL? {
        savedPage.map { AppLinks.bookingPage(slug: $0.slug) }
    }

    var availableNetworks: [BookingNetwork] {
        BookingNetwork.allCases.filter { network in
            page.socials.contains { $0.network == network } == false
        }
    }

    func normalizeSlug() {
        page.slug = BookingSlug.normalized(page.slug)
    }

    func add(_ network: BookingNetwork) {
        guard availableNetworks.contains(network) else { return }

        page.socials.append(BookingSocial(network: network))
    }

    func remove(_ network: BookingNetwork) {
        page.socials.removeAll { $0.network == network }
    }

    func save() -> Bool {
        guard canSave else { return false }

        page = page.cleaned
        savedPage = page
        return true
    }
}
