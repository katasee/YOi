import Foundation
import Testing
@testable import YOi

@MainActor
struct OnlineBookingViewModelTests {
    @Test func startsWithTheProfileNameAndNothingToShare() async {
        let screen = await loadedScreen()
        defer { screen.close() }

        #expect(screen.viewModel.page.displayName == "Anna")
        #expect(screen.viewModel.link == nil)
        #expect(screen.viewModel.slugProblem == nil)
        #expect(screen.viewModel.canSave == false)
    }

    @Test func nothingIsEditableBeforeLoading() async {
        let screen = Screen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page = BookingPage(isEnabled: true, slug: "new", displayName: "Anna")
        #expect(screen.viewModel.hasLoaded == false)
        #expect(screen.viewModel.canSave == false)

        let page = Task { await screen.viewModel.observePage() }
        defer { page.cancel() }
        await eventually { screen.viewModel.savedPage != nil }
        #expect(screen.viewModel.hasLoaded == false)

        screen.open()
        await eventually { screen.viewModel.hasLoaded }
    }

    @Test func failedListenerShowsFailureUntilTheNextSnapshot() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Brows"
        #expect(screen.viewModel.canSave)

        screen.pages.failListeners()
        await eventually { screen.viewModel.hasFailed }
        #expect(screen.viewModel.canSave == false)

        screen.services.failListeners()
        screen.open()
        await eventually { screen.viewModel.hasFailed == false }
        #expect(screen.viewModel.page.about == "Brows")
    }

    @Test func aServicesSnapshotDoesNotHideAFailedPage() async throws {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }

        screen.pages.failListeners()
        await eventually { screen.viewModel.hasFailed }
        try await screen.services.update(service(isActive: false))
        await eventually { screen.viewModel.lacksOfferedService }

        #expect(screen.viewModel.hasFailed)
    }

    @Test func storedPageReplacesAnEmptyForm() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.about = "Typed too early"

        screen.pages.push(openPage)
        await eventually { screen.viewModel.savedPage != nil }

        #expect(screen.viewModel.page == openPage)
    }

    @Test func snapshotFollowsAnUntouchedForm() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        var changed = openPage
        changed.about = "Changed on another phone"

        screen.pages.push(changed)
        await eventually { screen.viewModel.savedPage == changed }

        #expect(screen.viewModel.page == changed)
    }

    @Test func snapshotKeepsADraft() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Draft"
        var changed = openPage
        changed.address = "Kyiv"

        screen.pages.push(changed)
        await eventually { screen.viewModel.savedPage == changed }

        #expect(screen.viewModel.page.about == "Draft")
        #expect(screen.viewModel.page.address == "")
    }

    @Test func onlyAStoredPageLocksTheAddress() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page = openPage
        #expect(screen.viewModel.isLinkLocked == false)

        _ = await screen.viewModel.save()
        #expect(screen.viewModel.isLinkLocked)

        await screen.viewModel.close()
        #expect(screen.viewModel.isLinkLocked)
        #expect(screen.viewModel.address == URL(string: "https://getyoi.app/book/anna"))
    }

    @Test func anAddressSavedOnAnotherPhoneReplacesTheTypedOne() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.slug = "typed"
        screen.viewModel.page.about = "Draft"
        var changed = openPage
        changed.address = "Kyiv"

        screen.pages.push(changed)
        await eventually { screen.viewModel.savedPage == changed }

        #expect(screen.viewModel.page.slug == "anna")
        #expect(screen.viewModel.page.about == "Draft")
    }

    @Test(arguments: [true, false])
    func editDuringASaveStays(isStored: Bool) async {
        let screen = await loadedScreen(page: isStored ? openPage : nil)
        defer { screen.close() }
        screen.viewModel.page = openPage
        screen.viewModel.page.about = "Sent"
        screen.pages.saveDelay = .milliseconds(200)

        let save = Task { await screen.viewModel.save() }
        await eventually { screen.viewModel.isSaving }
        var stored = openPage
        stored.about = "Sent"
        screen.viewModel.page.about = "Edited"
        screen.pages.push(stored)
        await eventually { screen.viewModel.savedPage == stored }
        _ = await save.value

        #expect(screen.viewModel.page.about == "Edited")
        #expect(screen.viewModel.savedPage?.about == "Sent")
        #expect(screen.viewModel.canSave)
    }

    @Test func secondSaveWaitsForTheFirst() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Brows"
        screen.pages.saveDelay = .milliseconds(200)

        let first = Task { await screen.viewModel.save() }
        await eventually { screen.viewModel.isSaving }
        #expect(screen.viewModel.canSave == false)
        _ = await screen.viewModel.save()
        _ = await first.value

        #expect(screen.pages.saved.map(\.about) == ["Brows"])
        #expect(screen.viewModel.isSaving == false)
    }

    @Test(arguments: [BookingPageError.slugTaken, .invalid(.slug)])
    func refusedSlugShowsUntilItChanges(error: BookingPageError) async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "taken"
        screen.pages.saveError = error

        _ = await screen.viewModel.save()
        #expect(screen.viewModel.slugProblem == .unavailable)
        #expect(screen.viewModel.refusedField == .slug)
        #expect(screen.toastCenter.message == nil)
        #expect(screen.viewModel.canSave == false)

        screen.viewModel.page.slug = "free"
        #expect(screen.viewModel.slugProblem == nil)
        #expect(screen.viewModel.canSave)
    }

    @Test func takenAddressShowsAtOnceAndStopsTheSave() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.pages.takenSlugs = ["taken"]
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "taken"
        #expect(screen.viewModel.canSave)

        await screen.viewModel.checkSlug()
        #expect(screen.viewModel.slugProblem == .unavailable)
        #expect(screen.viewModel.isSlugFree == false)
        #expect(screen.viewModel.canSave == false)
        #expect(screen.viewModel.refusedField == nil)

        screen.viewModel.page.slug = "other"
        #expect(screen.viewModel.slugProblem == nil)
        #expect(screen.viewModel.canSave)
    }

    @Test func freeAddressShowsUntilItChanges() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "free"
        #expect(screen.viewModel.isSlugFree == false)

        await screen.viewModel.checkSlug()
        #expect(screen.viewModel.isSlugFree)

        screen.viewModel.page.slug = "other"
        #expect(screen.viewModel.isSlugFree == false)
    }

    @Test func aRefusedSaveOutweighsAFreeAnswer() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "taken"
        await screen.viewModel.checkSlug()
        #expect(screen.viewModel.isSlugFree)
        screen.pages.saveError = .slugTaken

        _ = await screen.viewModel.save()

        #expect(screen.viewModel.isSlugFree == false)
        #expect(screen.viewModel.slugProblem == .unavailable)
    }

    @Test func aLateAnswerDoesNotReplaceTheCurrentOne() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.pages.takenSlugs = ["taken"]
        screen.pages.checkDelay = .milliseconds(200)
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "taken"
        let late = Task { await screen.viewModel.checkSlug() }
        await eventually { screen.pages.checkedSlugs == ["taken"] }

        screen.pages.checkDelay = nil
        screen.viewModel.page.slug = "free"
        await screen.viewModel.checkSlug()
        await late.value

        #expect(screen.viewModel.isSlugFree)
    }

    @Test func aFailedCheckSaysNothingAndDoesNotBlock() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.pages.checkError = .network
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "anna"

        await screen.viewModel.checkSlug()

        #expect(screen.pages.checkedSlugs == ["anna"])
        #expect(screen.viewModel.slugProblem == nil)
        #expect(screen.viewModel.isSlugFree == false)
        #expect(screen.viewModel.canSave)
        #expect(screen.toastCenter.message == nil)
    }

    @Test func typingOnCancelsTheWaitingCheck() async {
        let screen = await loadedScreen(slugCheckDelay: .seconds(60))
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "ann"

        let check = Task { await screen.viewModel.checkSlug() }
        await settle()
        #expect(screen.pages.checkedSlugs.isEmpty)
        check.cancel()
        await check.value

        #expect(screen.pages.checkedSlugs.isEmpty)
    }

    @Test func onlyAnAddressThatCanBeChosenIsChecked() async {
        let locked = await loadedScreen(page: openPage)
        defer { locked.close() }
        #expect(locked.viewModel.slugToCheck == nil)

        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.slug = "anna"
        #expect(screen.viewModel.slugToCheck == nil)

        screen.viewModel.page.isEnabled = true
        #expect(screen.viewModel.slugToCheck == "anna")

        screen.viewModel.page.slug = "an"
        #expect(screen.viewModel.slugToCheck == nil)

        screen.viewModel.page.slug = "admin"
        #expect(screen.viewModel.slugToCheck == nil)
    }

    @Test func refusedViberShowsUntilItChanges() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.add(.viber)
        screen.viewModel.page.socials[0].contact = " 0501234567 "
        screen.pages.saveError = .invalid(.social(.viber))

        _ = await screen.viewModel.save()
        #expect(screen.viewModel.problem(in: .social(.viber)))
        #expect(screen.viewModel.refusedField == .social(.viber))
        #expect(screen.viewModel.problem(in: .about) == false)
        #expect(screen.toastCenter.message == nil)

        screen.viewModel.page.socials[0].contact = "+380501234567"
        #expect(screen.viewModel.problem(in: .social(.viber)) == false)
    }

    @Test func offlineSaveKeepsTheTextAndSaysSo() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Brows"
        screen.pages.saveError = .network

        let link = await screen.viewModel.save()

        #expect(link == nil)
        #expect(screen.viewModel.page.about == "Brows")
        #expect(screen.viewModel.canSave)
        #expect(screen.toastCenter.message?.text == String(localized: "onlineBooking.failure.network"))
        #expect(screen.toastCenter.message?.style == .failure)
    }

    @Test func otherFailuresReportTheSave() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Brows"
        screen.pages.saveError = .generic

        _ = await screen.viewModel.save()

        #expect(screen.toastCenter.showsSaveFailure)
    }

    @Test func openPageNeedsALinkToSave() async {
        let screen = await loadedScreen()
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        #expect(screen.viewModel.slugProblem == .format)
        #expect(screen.viewModel.canSave == false)

        screen.viewModel.page.slug = "anna"
        #expect(screen.viewModel.slugProblem == nil)
        #expect(screen.viewModel.canSave)
    }

    @Test func stoppedServicesDoNotCount() async {
        let screen = await loadedScreen(page: openPage, services: [service(isActive: false)])
        defer { screen.close() }
        screen.viewModel.page.about = "Brows"

        #expect(screen.viewModel.lacksOfferedService)
        #expect(screen.viewModel.canSave == false)
    }

    @Test func onlyALivePageAsksBeforeClosing() async {
        let draft = await loadedScreen()
        defer { draft.close() }
        draft.viewModel.page.isEnabled = true
        draft.viewModel.page.isEnabled = false
        #expect(draft.viewModel.needsCloseConfirmation == false)

        let live = await loadedScreen(page: openPage)
        defer { live.close() }
        #expect(live.viewModel.needsCloseConfirmation == false)

        live.viewModel.page.isEnabled = false
        #expect(live.viewModel.needsCloseConfirmation)

        live.viewModel.keepOpen()
        #expect(live.viewModel.page.isEnabled)
        #expect(live.viewModel.needsCloseConfirmation == false)
    }

    @Test func closingSavesAtOnceAndKeepsTheRest() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.about = "Draft"
        screen.viewModel.page.isEnabled = false

        await screen.viewModel.close()

        #expect(screen.pages.saved == [BookingPage(isEnabled: false, slug: "anna", displayName: "Anna")])
        #expect(screen.viewModel.page.about == "Draft")
        #expect(screen.viewModel.link == nil)
        #expect(screen.viewModel.needsCloseConfirmation == false)
        #expect(screen.toastCenter.message?.text == String(localized: "onlineBooking.closed"))
    }

    @Test func failedCloseTurnsThePageBackOn() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        screen.viewModel.page.isEnabled = false
        screen.pages.saveError = .network

        await screen.viewModel.close()

        #expect(screen.viewModel.page.isEnabled)
        #expect(screen.viewModel.link != nil)
        #expect(screen.toastCenter.message?.text == String(localized: "onlineBooking.failure.network"))
    }

    @Test func saveNeedsAName() async {
        let screen = await loadedScreen(displayName: "  ")
        defer { screen.close() }
        screen.viewModel.page.isEnabled = true
        screen.viewModel.page.slug = "anna"
        #expect(screen.viewModel.canSave == false)

        screen.viewModel.page.displayName = "Anna"
        #expect(screen.viewModel.canSave)
    }

    @Test func saveCleansThePageAndMovesTheLink() async {
        let screen = await loadedScreen(displayName: " Anna ")
        defer { screen.close() }
        let viewModel = screen.viewModel
        viewModel.page.isEnabled = true
        viewModel.page.slug = "anna"
        viewModel.add(.instagram)
        viewModel.add(.viber)
        viewModel.page.socials[0].contact = " anna.brows "

        let link = await viewModel.save()

        #expect(link == URL(string: "https://getyoi.app/book/anna"))
        #expect(viewModel.savedPage?.displayName == "Anna")
        #expect(viewModel.savedPage?.socials == [BookingSocial(network: .instagram, contact: "anna.brows")])
        #expect(viewModel.page == viewModel.savedPage)
        #expect(viewModel.canSave == false)
        #expect(screen.toastCenter.message == nil)
    }

    @Test func onlyANewOpenLinkIsPublished() async {
        let screen = await loadedScreen(page: openPage)
        defer { screen.close() }
        let viewModel = screen.viewModel

        viewModel.page.about = "Brows"
        let edited = await viewModel.save()
        #expect(edited == nil)
        #expect(screen.toastCenter.message?.text == String(localized: "onlineBooking.saved"))

        await viewModel.close()
        viewModel.page.isEnabled = true
        let reopened = await viewModel.save()
        #expect(reopened == URL(string: "https://getyoi.app/book/anna"))
    }

    @Test func eachNetworkIsAddedOnce() {
        let viewModel = Screen().viewModel
        viewModel.add(.telegram)
        viewModel.add(.telegram)

        #expect(viewModel.page.socials.map(\.network) == [.telegram])
        #expect(viewModel.availableNetworks == [.instagram, .facebook, .whatsapp, .viber])

        viewModel.remove(.telegram)
        #expect(viewModel.page.socials.isEmpty)
        #expect(viewModel.availableNetworks == BookingNetwork.allCases)
    }

    private var openPage: BookingPage {
        BookingPage(isEnabled: true, slug: "anna", displayName: "Anna")
    }

    private func service(isActive: Bool) -> Service {
        Service(
            id: "brows",
            name: "Brows",
            price: 450,
            isActive: isActive
        )
    }

    private func loadedScreen(
        displayName: String = "Anna",
        page: BookingPage? = nil,
        services: [Service]? = nil,
        slugCheckDelay: Duration = .zero
    ) async -> Screen {
        let screen = Screen(
            displayName: displayName,
            page: page,
            services: services ?? [service(isActive: true)],
            slugCheckDelay: slugCheckDelay
        )
        screen.open()
        await eventually { screen.viewModel.hasLoaded }

        return screen
    }
}

@MainActor
private final class Screen {
    let pages: FakeBookingPageRepository
    let services: FakeServiceRepository
    let toastCenter = ToastCenter()
    let viewModel: OnlineBookingViewModel
    private var observations: [Task<Void, Never>] = []

    init(
        displayName: String = "Anna",
        page: BookingPage? = nil,
        services: [Service] = [],
        slugCheckDelay: Duration = .zero
    ) {
        pages = FakeBookingPageRepository(page: page)
        self.services = FakeServiceRepository(services: services)
        viewModel = OnlineBookingViewModel(
            displayName: displayName,
            pageRepository: pages,
            serviceRepository: self.services,
            toastCenter: toastCenter,
            slugCheckDelay: slugCheckDelay
        )
    }

    func open() {
        close()
        observations = [
            Task { [viewModel] in await viewModel.observePage() },
            Task { [viewModel] in await viewModel.observeServices() }
        ]
    }

    func close() {
        observations.forEach { $0.cancel() }
        observations = []
    }
}
