import CoreGraphics
import Testing
@testable import YOi

@MainActor
struct OnboardingTourTests {
    private let repository = FakeOnboardingRepository()

    @Test func stepsFollowTheirOrder() {
        let tour = OnboardingTour(step: .welcome, repository: repository)

        for _ in 0..<4 {
            tour.advance()
        }

        #expect(repository.saved == [.windows, .sendSchedule, .booking, .finished])
    }

    @Test func stepsAlreadyDoneAreSkipped() {
        let tour = OnboardingTour(step: .welcome, repository: repository)

        tour.record([.windows])
        tour.advance()

        #expect(tour.step == .sendSchedule)
    }

    @Test func anotherTabPointsAtTheTabNotAtAnOldFrame() {
        let button = CGRect(x: 326, y: 71, width: 44, height: 44)
        let tour = OnboardingTour(step: .windows, repository: repository)
        tour.report(.fillMonth, frame: button)

        #expect(tour.highlight(selectedTab: .schedule) == .target(.fillMonth, button))
        #expect(tour.highlight(selectedTab: .cabinet) == .tab(.schedule))
    }

    @Test(arguments: ["services", "client"])
    func aRemovedStepContinuesFromTheWindows(_ stored: String) {
        #expect(profile(step: stored).tourStep == .windows)
    }

    @Test func otherStoredStepsStayAsTheyAre() {
        #expect(profile(step: "booking").tourStep == .booking)
        #expect(profile(step: "unknown").tourStep == nil)
        #expect(profile(step: nil).tourStep == nil)
    }

    private func profile(step: String?) -> UserProfile {
        UserProfile(
            uid: "u",
            name: "Олена",
            email: "a@b.c",
            onboardingStep: step,
            currency: nil
        )
    }
}
