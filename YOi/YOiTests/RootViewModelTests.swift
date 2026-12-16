import Testing
@testable import YOi

@MainActor
struct RootViewModelTests {
    @Test func signOutDisconnectsGoogleCalendar() async {
        let calendar = FakeGoogleCalendarRepository(session: "kate@gmail.com")
        let viewModel = makeViewModel(calendar)

        await viewModel.signOut()

        #expect(calendar.disconnectCount == 1)
        #expect(isSignedOut(viewModel.state))
    }

    @Test func resetDisconnectsGoogleCalendar() async {
        let calendar = FakeGoogleCalendarRepository(session: "kate@gmail.com")
        let viewModel = makeViewModel(calendar)

        await viewModel.reset()

        #expect(calendar.disconnectCount == 1)
        #expect(isSignedOut(viewModel.state))
    }

    private func makeViewModel(_ calendar: FakeGoogleCalendarRepository) -> RootViewModel {
        RootViewModel(
            repository: FakeAuthRepository(profile: profile),
            googleCalendar: calendar
        )
    }

    private var profile: UserProfile {
        UserProfile(uid: "kate", name: "Kate", email: "kate@gmail.com")
    }

    private func isSignedOut(_ state: RootViewModel.State) -> Bool {
        if case .signedOut = state { true } else { false }
    }
}
