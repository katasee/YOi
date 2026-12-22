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

    @Test func openPageNeedsAServiceToSaveButCanBeClosed() {
        let viewModel = OnlineBookingViewModel(
            displayName: "Anna",
            savedPage: savedPage,
            hasOfferedService: false
        )
        viewModel.page.about = "Brows"
        #expect(viewModel.canSave == false)

        viewModel.page.isEnabled = false
        #expect(viewModel.canSave)
    }

    @Test func closingWithABrokenLinkKeepsTheSavedPage() {
        let viewModel = OnlineBookingViewModel(displayName: "Anna", savedPage: savedPage)
        viewModel.page.slug = ""
        #expect(viewModel.canSave == false)

        viewModel.page.isEnabled = false
        #expect(viewModel.slugProblem == nil)

        let saved = viewModel.save()

        #expect(saved)
        #expect(viewModel.page == BookingPage(isEnabled: false, slug: "anna", displayName: "Anna"))
    }

    @Test func saveNeedsAName() {
        let viewModel = OnlineBookingViewModel(displayName: "  ")
        viewModel.page.slug = "anna"
        #expect(viewModel.canSave == false)

        viewModel.page.displayName = "Anna"
        #expect(viewModel.canSave)
    }

    @Test func saveCleansThePageAndMovesTheLink() {
        let viewModel = OnlineBookingViewModel(displayName: " Anna ")
        viewModel.page.slug = "anna"
        viewModel.add(.instagram)
        viewModel.add(.viber)
        viewModel.page.socials[0].contact = " anna.brows "

        let saved = viewModel.save()

        #expect(saved)
        #expect(viewModel.savedPage?.displayName == "Anna")
        #expect(viewModel.savedPage?.socials == [BookingSocial(network: .instagram, contact: "anna.brows")])
        #expect(viewModel.page == viewModel.savedPage)
        #expect(viewModel.canSave == false)

        viewModel.page.slug = "anna.new"
        #expect(viewModel.link == URL(string: "https://getyoi.app/book/anna"))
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
