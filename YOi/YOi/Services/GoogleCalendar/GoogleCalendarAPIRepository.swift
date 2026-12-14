import GoogleSignIn
import UIKit

struct GoogleCalendarAPIRepository: GoogleCalendarRepository {
    private static let scopes = [
        "https://www.googleapis.com/auth/calendar.calendarlist.readonly",
        "https://www.googleapis.com/auth/calendar.events.readonly"
    ]

    private let api: GoogleCalendarAPI

    init(api: GoogleCalendarAPI = GoogleCalendarAPI()) {
        self.api = api
    }

    @MainActor func restore() async -> String? {
        let signIn = GIDSignIn.sharedInstance

        guard signIn.hasPreviousSignIn(),
              let user = try? await signIn.restorePreviousSignIn() else { return nil }

        guard Self.hasScopes(user) else {
            signIn.signOut()
            return nil
        }

        return Self.email(of: user)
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

        return Self.email(of: result.user)
    }

    @MainActor func calendars() async throws -> [ExternalCalendar] {
        guard let user = GIDSignIn.sharedInstance.currentUser else { throw GoogleCalendarError.unavailable }

        let refreshed = try await user.refreshTokensIfNeeded()
        let account = Self.email(of: refreshed)
        let entries = try await api.calendarList(accessToken: refreshed.accessToken.tokenString)

        return entries.map { $0.calendar(account: account) }
    }

    @MainActor func disconnect() async {
        try? await GIDSignIn.sharedInstance.disconnect()
        GIDSignIn.sharedInstance.signOut()
    }

    private static func hasScopes(_ user: GIDGoogleUser) -> Bool {
        Set(scopes).isSubset(of: user.grantedScopes ?? [])
    }

    private static func email(of user: GIDGoogleUser) -> String {
        user.profile?.email ?? ""
    }
}
