import Foundation

enum AppLinks {
    static let privacyPolicy = URL(string: "https://getyoi.app/privacy/")!
    static let supportEmail = "yoi.app.support@gmail.com"
    static let support = URL(string: "mailto:\(supportEmail)")!

    private static let booking = URL(string: "https://getyoi.app/book")!

    static func bookingPage(slug: String) -> URL {
        booking.appending(path: slug)
    }
}
