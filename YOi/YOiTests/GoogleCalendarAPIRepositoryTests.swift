import Foundation
import Testing
@testable import YOi

struct GoogleCalendarAPIRepositoryTests {
    @Test(arguments: [
        NSError(domain: "com.google.GIDSignIn", code: -4),
        NSError(domain: "com.google.GIDSignIn", code: -11),
        NSError(domain: "org.openid.appauth.oauth_token", code: -10)
    ])
    func revokedGrantIsExpired(_ error: NSError) {
        #expect(GoogleCalendarAPIRepository.calendarError(error) == .expired)
    }

    @Test(arguments: [
        NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet),
        NSError(domain: "org.openid.appauth.general", code: -5),
        NSError(domain: "com.google.GIDSignIn", code: -2)
    ])
    func otherFailureIsUnavailable(_ error: NSError) {
        #expect(GoogleCalendarAPIRepository.calendarError(error) == .unavailable)
    }

    @Test func unauthorizedResponseIsExpired() {
        #expect(GoogleCalendarAPIRepository.calendarError(HTTPError.status(401)) == .expired)
    }

    @Test func expiredWhateverTheBody() {
        let error = HTTPError.status(401, body: Data("x".utf8))

        #expect(GoogleCalendarAPIRepository.calendarError(error) == .expired)
    }

    @Test(arguments: [HTTPError.status(403), .status(500), .invalidResponse])
    func otherResponseIsUnavailable(_ error: HTTPError) {
        #expect(GoogleCalendarAPIRepository.calendarError(error) == .unavailable)
    }

    @Test func calendarErrorPassesThrough() {
        #expect(GoogleCalendarAPIRepository.calendarError(GoogleCalendarError.expired) == .expired)
        #expect(GoogleCalendarAPIRepository.calendarError(GoogleCalendarError.unavailable) == .unavailable)
    }
}
