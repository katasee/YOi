import Foundation
import Observation

@MainActor
@Observable
final class OnlineBookingViewModel {
    private struct Refusal {
        let field: BookingPageField
        let text: String?
    }

    private struct SlugAnswer {
        let slug: String
        let isFree: Bool
    }

    var page: BookingPage

    private(set) var savedPage: BookingPage?
    private(set) var isSaving = false

    private var services: [Service]?
    private var hasLoadedPage = false
    private var hasPageFailed = false
    private var hasServicesFailed = false
    private var refusal: Refusal?
    private var slugAnswer: SlugAnswer?

    private let pageRepository: BookingPageRepository
    private let serviceRepository: ServiceRepository
    private let toastCenter: ToastCenter
    private let slugCheckDelay: Duration

    init(
        displayName: String,
        pageRepository: BookingPageRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter,
        slugCheckDelay: Duration = .milliseconds(500)
    ) {
        page = BookingPage(displayName: displayName)
        self.pageRepository = pageRepository
        self.serviceRepository = serviceRepository
        self.toastCenter = toastCenter
        self.slugCheckDelay = slugCheckDelay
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

        return BookingSlug.problem(in: page.slug) ?? (isSlugTaken ? .unavailable : nil)
    }

    var isSlugFree: Bool {
        slugToCheck != nil && slugProblem == nil && currentSlugAnswer?.isFree == true
    }

    var slugToCheck: String? {
        guard
            page.isEnabled,
            isLinkLocked == false,
            BookingSlug.problem(in: page.slug) == nil
        else { return nil }

        return page.slug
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
            && slugProblem == nil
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

    var isLinkLocked: Bool {
        savedPage != nil
    }

    var address: URL {
        AppLinks.bookingPage(slug: page.slug)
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
        guard let refusal, refusal.field == field else { return false }

        return refusal.text == page.cleaned.text(in: field)
    }

    func normalizeSlug() {
        page.slug = BookingSlug.normalized(page.slug)
    }

    func checkSlug() async {
        guard
            let slug = slugToCheck,
            (try? await Task.sleep(for: slugCheckDelay)) != nil,
            let isFree = try? await pageRepository.isSlugFree(slug),
            slug == slugToCheck
        else { return }

        slugAnswer = SlugAnswer(slug: slug, isFree: isFree)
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

    private var isSlugTaken: Bool {
        problem(in: .slug) || currentSlugAnswer?.isFree == false
    }

    private var currentSlugAnswer: SlugAnswer? {
        slugAnswer?.slug == page.slug ? slugAnswer : nil
    }

    private func receive(_ stored: BookingPage?) {
        let isUntouched = savedPage == nil || page == savedPage
        savedPage = stored

        guard let stored else { return }

        if isUntouched, isSaving == false {
            page = stored
        } else {
            page.slug = stored.slug
        }
    }

    private func handleFailedSave(_ error: Error, of sent: BookingPage) {
        switch error as? BookingPageError {
        case .slugTaken:
            refusal = Refusal(field: .slug, text: sent.slug)
        case .invalid(let field):
            refusal = Refusal(field: field, text: sent.text(in: field))
        case .network, .generic, nil:
            showFailure(error)
        }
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
