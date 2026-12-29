import Foundation

enum CabinetBooking {
    case unknown
    case off
    case on(link: URL, statusText: String?)
}
