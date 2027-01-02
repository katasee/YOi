import Testing
@testable import YOi

@MainActor
struct SetupFlowTests {
    @Test func backReturnsToThePreviousScreen() {
        let flow = SetupFlow(screen: .importing)

        flow.open(.text)
        flow.goBack()

        #expect(flow.screen == .importing)
        #expect(flow.canGoBack == false)
    }

    @Test func aDoubleTapOpensTheScreenOnce() {
        let flow = SetupFlow(screen: .benefits)

        flow.open(.importing)
        flow.open(.importing)
        flow.goBack()

        #expect(flow.screen == .benefits)
    }

    @Test func nothingLeadsBackPastSavedServices() {
        let flow = SetupFlow(screen: .review)

        flow.open(.services)
        flow.finishServices()

        #expect(flow.screen == .hoursDemo)
        #expect(flow.canGoBack == false)
    }

    @Test func anotherProfessionReturnsToTheReview() {
        let flow = SetupFlow(screen: .importing)

        flow.open(.review)
        flow.open(.profession)
        flow.finishProfession(hasBookings: true)

        #expect(flow.screen == .review)

        flow.goBack()

        #expect(flow.screen == .importing)
    }

    @Test func aProfessionFromTheListReturnsToTheReview() {
        let flow = SetupFlow(screen: .importing)
        flow.open(.review)
        flow.open(.profession)
        flow.open(.otherProfessions)

        flow.finishProfession(hasBookings: true)

        #expect(flow.screen == .review)

        flow.goBack()

        #expect(flow.screen == .importing)
    }

    @Test func aDoubleTapOnAProfessionStaysInTheReview() {
        let flow = SetupFlow(screen: .review)
        flow.open(.profession)

        flow.finishProfession(hasBookings: true)
        flow.finishProfession(hasBookings: true)

        #expect(flow.screen == .review)
    }

    @Test func anEmptiedReviewIsNotReturnedTo() {
        let flow = SetupFlow(screen: .review)

        flow.open(.profession)
        flow.finishProfession(hasBookings: false)

        #expect(flow.screen == .usualServices)
    }

    @Test func professionWithoutBookingsOpensUsualServices() {
        let flow = SetupFlow(screen: .importing)

        flow.open(.profession)
        flow.finishProfession(hasBookings: false)

        #expect(flow.screen == .usualServices)
    }

    @Test func createdLinkSkipsTheReminder() {
        let flow = SetupFlow(screen: .link)

        flow.finishLink(created: true)

        #expect(flow.screen == .ready)
        #expect(flow.hasLink)
        #expect(flow.canGoBack == false)
    }

    @Test func laterOffersTheReminder() {
        let flow = SetupFlow(screen: .link)

        flow.finishLink(created: false)

        #expect(flow.screen == .reminder)
        #expect(flow.hasLink == false)
    }
}
