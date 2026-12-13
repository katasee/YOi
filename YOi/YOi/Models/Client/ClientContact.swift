import Foundation

enum ClientContact: Hashable, Identifiable {
    case instagramProfile(handle: String)
    case telegramProfile(username: String)
    case whatsapp(phone: String)
    case viber(phone: String)
    case telegram(phone: String)
    case call(phone: String)
    case sms(phone: String)

    var id: Self { self }

    var url: URL? {
        switch self {
        case .instagramProfile(let handle): URL(string: "https://instagram.com/" + handle)
        case .telegramProfile(let username): URL(string: "https://t.me/" + username)
        case .whatsapp(let phone): URL(string: "https://wa.me/" + Self.digits(phone))
        case .viber(let phone): URL(string: "viber://chat?number=%2B" + Self.digits(phone))
        case .telegram(let phone): URL(string: "https://t.me/+" + Self.digits(phone))
        case .call(let phone): URL(string: "tel:" + phone)
        case .sms(let phone): URL(string: "sms:" + phone)
        }
    }

    var canCarryMessage: Bool {
        switch self {
        case .call: false
        default: true
        }
    }

    func url(message: String) -> URL? {
        let body = message.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""

        switch self {
        case .sms(let phone): return URL(string: "sms:" + phone + "&body=" + body)
        case .whatsapp(let phone): return URL(string: "https://wa.me/" + Self.digits(phone) + "?text=" + body)
        default: return url
        }
    }

    private static func digits(_ phone: String) -> String {
        phone.filter(\.isNumber)
    }
}
