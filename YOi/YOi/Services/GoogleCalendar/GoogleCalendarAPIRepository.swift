import GoogleSignIn
import UIKit

struct GoogleCalendarAPIRepository: GoogleCalendarRepository {
    private enum Key {
        static let account = "googleCalendar.account"
    }

    private static let scopes = [
        "https://www.googleapis.com/auth/calendar.calendarlist.readonly",
        "https://www.googleapis.com/auth/calendar.events.readonly"
    ]

    private static let tokenErrorDomain = "org.openid.appauth.oauth_token"

    private let api: GoogleCalendarAPI

    init(api: GoogleCalendarAPI = GoogleCalendarAPI()) {
        self.api = api
    }

    @MainActor var account: String? {
        UserDefaults.standard.string(forKey: Key.account)
    }

    @MainActor func connect() async throws -> String? {
        let signIn = GIDSignIn.sharedInstance

        guard signIn.configuration != nil,
              let presenter = UIApplication.shared.topViewController else { throw GoogleCalendarError.unavailable }

        let result: GIDSignInResult

        do {
            result = try await signIn.signIn(
                withPresenting: presenter,
                hint: nil,
                additionalScopes: Self.scopes
            )
        } catch let error as GIDSignInError where error.code == .canceled {
            return nil
        }

        guard Self.hasScopes(result.user) else {
            signIn.signOut()
            throw GoogleCalendarError.missingScopes
        }

        let email = Self.email(of: result.user)
        UserDefaults.standard.set(email, forKey: Key.account)
        return email
    }

    @MainActor func calendars() async throws -> [ExternalCalendar] {
        let user = try await user()
        let account = Self.email(of: user)
        let entries = try await read { try await api.calendarList(accessToken: user.accessToken.tokenString) }

        return entries.map { $0.calendar(account: account) }
    }

    @MainActor func events(in calendars: [ExternalCalendar], from start: Date, to end: Date) async throws -> [ExternalEvent] {
        guard calendars.isEmpty == false else { return [] }

        let token = try await user().accessToken.tokenString

        return try await read { [api] in
            try await withThrowingTaskGroup(of: [ExternalEvent].self) { group in
                for calendar in calendars {
                    group.addTask {
                        let entries = try await api.events(
                            calendarId: calendar.id,
                            from: start,
                            to: end,
                            accessToken: token
                        )
                        return entries.flatMap { $0.events(in: calendar) }
                    }
                }

                return try await group.reduce(into: []) { $0 += $1 }
            }
        }
    }

    @MainActor func disconnect() async {
        UserDefaults.standard.removeObject(forKey: Key.account)
        try? await GIDSignIn.sharedInstance.disconnect()
        GIDSignIn.sharedInstance.signOut()
    }

    @MainActor private func user() async throws -> GIDGoogleUser {
        let signIn = GIDSignIn.sharedInstance

        return try await read {
            if let user = signIn.currentUser {
                return try await user.refreshTokensIfNeeded()
            }

            guard signIn.hasPreviousSignIn() else { throw GoogleCalendarError.expired }

            let user = try await signIn.restorePreviousSignIn()

            guard Self.hasScopes(user) else {
                signIn.signOut()
                throw GoogleCalendarError.expired
            }

            return try await user.refreshTokensIfNeeded()
        }
    }

    @MainActor private func read<Value>(_ work: () async throws -> Value) async throws -> Value {
        do {
            return try await work()
        } catch {
            throw Self.calendarError(error)
        }
    }

    static func calendarError(_ error: Error) -> GoogleCalendarError {
        if let error = error as? GoogleCalendarError {
            return error
        }

        if let error = error as? HTTPError, error == .status(401) {
            return .expired
        }

        if let error = error as? GIDSignInError, [.hasNoAuthInKeychain, .refreshTokenExpired].contains(error.code) {
            return .expired
        }

        return (error as NSError).domain == tokenErrorDomain ? .expired : .unavailable
    }

    private static func hasScopes(_ user: GIDGoogleUser) -> Bool {
        Set(scopes).isSubset(of: user.grantedScopes ?? [])
    }

    private static func email(of user: GIDGoogleUser) -> String {
        user.profile?.email ?? ""
    }
}
