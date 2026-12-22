import Foundation

enum AppLinks {
    static let privacyPolicy = URL(string: "https://getyoi.app/privacy/")!

    private static let booking = URL(string: "https://getyoi.app/book")!

    static func bookingPage(slug: String) -> URL {
        booking.appending(path: slug)
    }
}
