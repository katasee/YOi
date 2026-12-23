import Foundation
import Observation

@MainActor
@Observable
final class OnlineBookingViewModel {
    enum SaveResult {
        case published
        case updated
    }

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
        guard page.isEnabled else { return nil }

        return BookingSlug.problem(in: page.slug)
    }

    var canSave: Bool {
        let cleaned = page.cleaned

        return page.isEnabled
            && hasOfferedService
            && cleaned != savedPage
            && cleaned.displayName.isEmpty == false
            && BookingSlug.problem(in: cleaned.slug) == nil
    }

    var needsCloseConfirmation: Bool {
        page.isEnabled == false && savedPage?.isEnabled == true
    }

    var link: URL? {
        savedPage?.publicLink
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

    func save() -> SaveResult? {
        guard canSave else { return nil }

        let previousLink = link
        page = page.cleaned
        savedPage = page

        return link == previousLink ? .updated : .published
    }

    func close() {
        page.isEnabled = false
        savedPage?.isEnabled = false
    }

    func keepOpen() {
        page.isEnabled = true
    }
}
