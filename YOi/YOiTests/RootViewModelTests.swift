import Foundation
import Testing
@testable import YOi

@MainActor
struct RootViewModelTests {
    private final class SignedInCheck: DeviceRepository {
        let auth: FakeAuthRepository
        private(set) var wasSignedIn: [Bool] = []

        init(auth: FakeAuthRepository) {
            self.auth = auth
        }

        func save(token: String) async throws {}

        func remove(token: String) async throws {
            wasSignedIn.append(auth.currentUserId != nil)
        }
    }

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

    @Test func signOutRemovesDigests() async {
        let notifications = FakeNotificationScheduler()
        let viewModel = makeViewModel(notifications: notifications)

        await viewModel.signOut()

        #expect(notifications.removeCount == 1)
    }

    @Test func resetRemovesDigests() async {
        let notifications = FakeNotificationScheduler()
        let viewModel = makeViewModel(notifications: notifications)

        await viewModel.reset()

        #expect(notifications.removeCount == 1)
    }

    @Test func signOutRemovesTheDeviceWhileStillSignedIn() async throws {
        let auth = FakeAuthRepository(profile: profile)
        let devices = SignedInCheck(auth: auth)
        let pushDevice = makePushDevice(devices)
        try await pushDevice.connect()

        await makeViewModel(auth: auth, pushDevice: pushDevice).signOut()

        #expect(devices.wasSignedIn == [true])
        #expect(auth.currentUserId == nil)
        #expect(pushDevice.isOn == false)
    }

    @Test func aFailedSignOutKeepsThePushesOn() async throws {
        let devices = FakeDeviceRepository()
        let pushDevice = makePushDevice(devices)
        try await pushDevice.connect()

        await makeViewModel(auth: FailingAuthRepository(), pushDevice: pushDevice).signOut()

        #expect(pushDevice.isOn)
        #expect(devices.tokens.count == 1)
    }

    @Test func aFailedSignOutLeavesPushesOffIfTheyWere() async {
        let devices = FakeDeviceRepository()

        await makeViewModel(auth: FailingAuthRepository(), pushDevice: makePushDevice(devices)).signOut()

        #expect(devices.saveCount == 0)
    }

    @Test func resetForgetsTheDeviceWithoutTheServer() async throws {
        let devices = FakeDeviceRepository()
        let pushDevice = makePushDevice(devices)
        try await pushDevice.connect()

        await makeViewModel(pushDevice: pushDevice).reset()

        #expect(pushDevice.isOn == false)
        #expect(devices.removeCount == 0)
    }

    private func makePushDevice(_ repository: DeviceRepository) -> BookingPushDevice {
        BookingPushDevice(
            registrar: FakePushRegistrar(),
            repository: repository,
            defaults: UserDefaults(suiteName: UUID().uuidString)!
        )
    }

    private func makeViewModel(
        _ calendar: FakeGoogleCalendarRepository = FakeGoogleCalendarRepository(),
        notifications: FakeNotificationScheduler = FakeNotificationScheduler(),
        auth: AuthRepository? = nil,
        pushDevice: BookingPushDevice? = nil
    ) -> RootViewModel {
        RootViewModel(
            repository: auth ?? FakeAuthRepository(profile: profile),
            googleCalendar: calendar,
            notifications: notifications,
            pushDevice: pushDevice ?? makePushDevice(FakeDeviceRepository())
        )
    }

    private var profile: UserProfile {
        UserProfile(uid: "kate", name: "Kate", email: "kate@gmail.com")
    }

    private func isSignedOut(_ state: RootViewModel.State) -> Bool {
        if case .signedOut = state { true } else { false }
    }
}
