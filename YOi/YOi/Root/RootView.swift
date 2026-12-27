import SwiftUI

struct RootView: View {
    @State private var viewModel: RootViewModel
    @State private var pushDevice: BookingPushDevice
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    private let repositories: AppRepositories
    private let notificationTaps: NotificationTaps

    init(
        repositories: AppRepositories,
        notificationTaps: NotificationTaps,
        pushRegistrar: PushRegistrar
    ) {
        self.repositories = repositories
        self.notificationTaps = notificationTaps
        let pushDevice = BookingPushDevice(registrar: pushRegistrar, repository: repositories.devices)
        _pushDevice = State(initialValue: pushDevice)
        _viewModel = State(
            initialValue: RootViewModel(
                repository: repositories.auth,
                googleCalendar: repositories.googleCalendar,
                notifications: repositories.notifications,
                pushDevice: pushDevice
            )
        )
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                LaunchView()
            case .signedOut:
                VStack(spacing: 0) {
                    if let failure = viewModel.failure {
                        Text(failure.messageKey)
                            .font(.elmsSans(.regular, 13))
                            .foregroundStyle(.red)
                            .padding()
                    }
                    AuthView {
                        await viewModel.refresh()
                    }
                }
            case .awaitingVerification(let email):
                VerifyEmailView(
                    viewModel: VerifyEmailViewModel(email: email),
                    onVerified: { await viewModel.refresh() },
                    onSignOut: { Task { await viewModel.signOut() } }
                )
                .id(email)
            case .signedIn(let profile):
                MasterRootView(
                    profile: profile,
                    repositories: repositories,
                    notificationTaps: notificationTaps,
                    pushDevice: pushDevice,
                    onSignOut: { Task { await viewModel.signOut() } },
                    onAccountDeleted: { Task { await viewModel.reset() } }
                )
                .id(profile.uid)
            }
        }
        .preferredColorScheme(appearance.colorScheme)
        .task {
            await viewModel.refresh()
        }
    }
}

#if DEBUG
#Preview {
    RootView(
        repositories: .fake(),
        notificationTaps: NotificationTaps(),
        pushRegistrar: FakePushRegistrar()
    )
}
#endif
