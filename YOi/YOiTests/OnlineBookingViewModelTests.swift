import Foundation
import Testing
@testable import YOi

@MainActor
struct OnlineBookingViewModelTests {
    @Test func startsWithTheProfileNameAndNothingToShare() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna")

        #expect(viewModel.page.displayName == "Anna")
        #expect(viewModel.link == nil)
        #expect(viewModel.slugProblem == nil)
        #expect(viewModel.canSave == false)
    }

    @Test func openPageNeedsALinkToSave() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna")
        viewModel.page.isEnabled = true
        #expect(viewModel.slugProblem == .format)
        #expect(viewModel.canSave == false)

        viewModel.page.slug = "anna"
        #expect(viewModel.slugProblem == nil)
        #expect(viewModel.canSave)
    }

    @Test func openPageNeedsAServiceToSave() {
        let viewModel = OnlineBookingViewModel(
            displayName: "Anna",
            savedPage: savedPage,
            hasOfferedService: false
        )
        viewModel.page.about = "Brows"

        #expect(viewModel.canSave == false)
    }

    @Test func onlyALivePageAsksBeforeClosing() {
        let draft = OnlineBookingViewModel(displayName: "Anna")
        draft.page.isEnabled = true
        draft.page.isEnabled = false
        #expect(draft.needsCloseConfirmation == false)

        let live = OnlineBookingViewModel(displayName: "Anna", savedPage: savedPage)
        #expect(live.needsCloseConfirmation == false)

        live.page.isEnabled = false
        #expect(live.needsCloseConfirmation)

        live.keepOpen()
        #expect(live.page.isEnabled)
        #expect(live.needsCloseConfirmation == false)
    }

    @Test func closingSavesAtOnceAndKeepsTheRest() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna", savedPage: savedPage)
        viewModel.page.slug = ""
        viewModel.page.isEnabled = false

        viewModel.close()

        #expect(viewModel.savedPage == BookingPage(isEnabled: false, slug: "anna", displayName: "Anna"))
        #expect(viewModel.link == nil)
        #expect(viewModel.needsCloseConfirmation == false)
        #expect(viewModel.canSave == false)
    }

    @Test func saveNeedsAName() {
        let viewModel = OnlineBookingViewModel(displayName: "  ")
        viewModel.page.isEnabled = true
        viewModel.page.slug = "anna"
        #expect(viewModel.canSave == false)

        viewModel.page.displayName = "Anna"
        #expect(viewModel.canSave)
    }

    @Test func saveCleansThePageAndMovesTheLink() {
        let viewModel = OnlineBookingViewModel(displayName: " Anna ")
        viewModel.page.isEnabled = true
        viewModel.page.slug = "anna"
        viewModel.add(.instagram)
        viewModel.add(.viber)
        viewModel.page.socials[0].contact = " anna.brows "

        let result = viewModel.save()

        #expect(result == .published)
        #expect(viewModel.savedPage?.displayName == "Anna")
        #expect(viewModel.savedPage?.socials == [BookingSocial(network: .instagram, contact: "anna.brows")])
        #expect(viewModel.page == viewModel.savedPage)
        #expect(viewModel.canSave == false)

        viewModel.page.slug = "anna.new"
        #expect(viewModel.link == URL(string: "https://getyoi.app/book/anna"))
    }

    @Test func onlyANewOpenLinkIsPublished() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna", savedPage: savedPage)

        viewModel.page.about = "Brows"
        let edited = viewModel.save()
        #expect(edited == .updated)

        viewModel.page.slug = "anna.new"
        let renamed = viewModel.save()
        #expect(renamed == .published)

        viewModel.close()
        viewModel.page.isEnabled = true
        let reopened = viewModel.save()
        #expect(reopened == .published)

        let unchanged = viewModel.save()
        #expect(unchanged == nil)
    }

    @Test func eachNetworkIsAddedOnce() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna")
        viewModel.add(.telegram)
        viewModel.add(.telegram)

        #expect(viewModel.page.socials.map(\.network) == [.telegram])
        #expect(viewModel.availableNetworks == [.instagram, .facebook, .whatsapp, .viber])

        viewModel.remove(.telegram)
        #expect(viewModel.page.socials.isEmpty)
        #expect(viewModel.availableNetworks == BookingNetwork.allCases)
    }

    private var savedPage: BookingPage {
        BookingPage(isEnabled: true, slug: "anna", displayName: "Anna")
    }
}
