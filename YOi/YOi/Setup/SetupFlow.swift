import Observation

@MainActor
@Observable
final class SetupFlow {
    private(set) var screen: SetupScreen
    private(set) var hasLink = false

    private var history: [SetupScreen] = []

    init(screen: SetupScreen = .welcome) {
        self.screen = screen
    }

    var canGoBack: Bool {
        history.isEmpty == false
    }

    func open(_ screen: SetupScreen) {
        guard screen != self.screen else { return }

        history.append(self.screen)
        self.screen = screen
    }

    func goBack() {
        guard let previous = history.popLast() else { return }

        screen = previous
    }

    func finishServices() {
        openForGood(.hoursDemo)
    }

    func finishProfession(hasBookings: Bool) {
        guard screen == .profession || screen == .otherProfessions else { return }

        if hasBookings, let index = history.lastIndex(of: .review) {
            history.removeSubrange(index...)
            screen = .review
        } else {
            open(.usualServices)
        }
    }

    func finishLink(created: Bool) {
        hasLink = created

        if created {
            openForGood(.ready)
        } else {
            open(.reminder)
        }
    }

    private func openForGood(_ screen: SetupScreen) {
        history = []
        self.screen = screen
    }
}
