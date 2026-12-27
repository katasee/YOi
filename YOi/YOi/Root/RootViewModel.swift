import Foundation
import Observation

@MainActor
@Observable
final class RootViewModel {
    enum State {
        case loading
        case signedOut
        case awaitingVerification(email: String)
        case signedIn(UserProfile)
    }

    var state: State = .loading
    private(set) var failure: AuthFailure?

    private let repository: AuthRepository
    private let googleCalendar: GoogleCalendarRepository
    private let notifications: NotificationScheduler
    private let pushDevice: BookingPushDevice

    init(
        repository: AuthRepository = FirebaseAuthRepository(),
        googleCalendar: GoogleCalendarRepository = GoogleCalendarAPIRepository(),
        notifications: NotificationScheduler = UserNotificationScheduler(),
        pushDevice: BookingPushDevice
    ) {
        self.repository = repository
        self.googleCalendar = googleCalendar
        self.notifications = notifications
        self.pushDevice = pushDevice
    }

    func refresh() async {
        guard repository.currentUserId != nil else {
            state = .signedOut
            return
        }

        if repository.isEmailVerified == false {
            try? await repository.reloadUser()

            guard repository.isEmailVerified else {
                failure = nil
                state = .awaitingVerification(email: repository.currentEmail ?? "")
                return
            }

            try? await repository.refreshIdToken()
        }

        do {
            let profile = try await loadProfile()
            failure = nil
            state = .signedIn(profile)
        } catch let error as AccountError {
            failure = AuthFailure(error)
            state = .signedOut
        } catch {
            failure = .generic
            state = .signedOut
        }
    }

    func reset() async {
        await googleCalendar.disconnect()
        await notifications.removeDigests()
        pushDevice.forget()
        try? await repository.signOut()
        failure = nil
        state = .signedOut
    }

    func signOut() async {
        await googleCalendar.disconnect()
        let hadPushes = pushDevice.isOn
        await pushDevice.disconnect()

        do {
            try await repository.signOut()
            await notifications.removeDigests()
            failure = nil
            state = .signedOut
        } catch {
            failure = .generic

            if hadPushes {
                try? await pushDevice.connect()
            }
        }
    }

    private func loadProfile() async throws -> UserProfile {
        do {
            return try await repository.fetchProfile()
        } catch AccountError.profileNotFound {
            try await repository.createProfile(name: defaultName)
            return try await repository.fetchProfile()
        }
    }

    private var defaultName: String {
        let displayName = repository.currentDisplayName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard displayName.isEmpty else { return displayName }

        let email = repository.currentEmail ?? ""
        return email.split(separator: "@").first.map(String.init) ?? email
    }
}
