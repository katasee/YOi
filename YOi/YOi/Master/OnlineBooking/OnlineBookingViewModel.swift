import Foundation
import Observation

@MainActor
@Observable
final class OnlineBookingViewModel {
    private struct Refusal {
        let field: BookingPageField
        let text: String?
        let slugProblem: BookingSlug.Problem
    }

    var page: BookingPage

    private(set) var savedPage: BookingPage?
    private(set) var isSaving = false

    private var services: [Service]?
    private var hasLoadedPage = false
    private var hasPageFailed = false
    private var hasServicesFailed = false
    private var refusal: Refusal?

    private let pageRepository: BookingPageRepository
    private let serviceRepository: ServiceRepository
    private let toastCenter: ToastCenter

    init(
        displayName: String,
        pageRepository: BookingPageRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter
    ) {
        page = BookingPage(displayName: displayName)
        self.pageRepository = pageRepository
        self.serviceRepository = serviceRepository
        self.toastCenter = toastCenter
    }

    var hasLoaded: Bool {
        hasLoadedPage && services != nil
    }

    var hasFailed: Bool {
        hasPageFailed || hasServicesFailed
    }

    var lacksOfferedService: Bool {
        services?.contains(where: \.isOffered) == false
    }

    var slugProblem: BookingSlug.Problem? {
        guard page.isEnabled else { return nil }

        return BookingSlug.problem(in: page.slug) ?? refusal(in: .slug)?.slugProblem
    }

    var canSave: Bool {
        let cleaned = page.cleaned

        return hasLoaded
            && hasFailed == false
            && isSaving == false
            && page.isEnabled
            && lacksOfferedService == false
            && cleaned != savedPage
            && cleaned.displayName.isEmpty == false
            && BookingSlug.problem(in: cleaned.slug) == nil
    }

    var refusedField: BookingPageField? {
        refusal?.field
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

    func observePage() async {
        do {
            for try await stored in pageRepository.observePage() {
                receive(stored)
                hasLoadedPage = true
                hasPageFailed = false
            }
        } catch {
            hasPageFailed = true
        }
    }

    func observeServices() async {
        do {
            for try await updatedServices in serviceRepository.observeServices() {
                services = updatedServices
                hasServicesFailed = false
            }
        } catch {
            hasServicesFailed = true
        }
    }

    func problem(in field: BookingPageField) -> Bool {
        refusal(in: field) != nil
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

    func save() async -> URL? {
        guard canSave else { return nil }

        let previousLink = link
        let draft = page
        let sent = draft.cleaned
        refusal = nil
        isSaving = true
        defer { isSaving = false }

        do {
            let saved = try await pageRepository.save(sent)
            savedPage = saved
            if page == draft {
                page = saved
            }
        } catch {
            handleFailedSave(error, of: sent)
            return nil
        }

        guard link == previousLink else { return link }

        toastCenter.show(.bookingPageSaved)
        return nil
    }

    func close() async {
        guard isSaving == false, var closed = savedPage else { return }

        closed.isEnabled = false
        isSaving = true
        defer { isSaving = false }

        do {
            savedPage = try await pageRepository.save(closed)
            toastCenter.show(.bookingPageClosed)
        } catch {
            page.isEnabled = true
            showFailure(error)
        }
    }

    func keepOpen() {
        page.isEnabled = true
    }

    private func receive(_ stored: BookingPage?) {
        let isUntouched = savedPage == nil || page == savedPage
        savedPage = stored

        guard let stored, isUntouched, isSaving == false else { return }

        page = stored
    }

    private func refusal(in field: BookingPageField) -> Refusal? {
        guard let refusal, refusal.field == field, refusal.text == page.cleaned.text(in: field) else { return nil }

        return refusal
    }

    private func handleFailedSave(_ error: Error, of sent: BookingPage) {
        switch error as? BookingPageError {
        case .slugTaken:
            refuse(.slug, in: sent, slugProblem: .unavailable)
        case .invalid(let field):
            refuse(field, in: sent)
        case .network, .noOfferedService, .generic, nil:
            showFailure(error)
        }
    }

    private func refuse(
        _ field: BookingPageField,
        in sent: BookingPage,
        slugProblem: BookingSlug.Problem = .format
    ) {
        refusal = Refusal(
            field: field,
            text: sent.text(in: field),
            slugProblem: slugProblem
        )
    }

    private func showFailure(_ error: Error) {
        if error as? BookingPageError == .network {
            toastCenter.show(.bookingPageOffline)
        } else {
            toastCenter.reportSaveFailure()
        }
    }
}

private extension ToastMessage {
    static var bookingPageSaved: ToastMessage {
        ToastMessage(text: String(localized: "onlineBooking.saved"), style: .success)
    }

    static var bookingPageClosed: ToastMessage {
        ToastMessage(text: String(localized: "onlineBooking.closed"), style: .success)
    }

    static var bookingPageOffline: ToastMessage {
        ToastMessage(text: String(localized: "onlineBooking.failure.network"), style: .failure)
    }
}
