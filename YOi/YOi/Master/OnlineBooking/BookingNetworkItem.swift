import SwiftUI

struct BookingNetworkItem {
    let titleKey: LocalizedStringKey
    let logo: ImageResource
    let placeholderKey: LocalizedStringKey
    let keyboard: UIKeyboardType

    init(network: BookingNetwork) {
        switch network {
        case .instagram:
            titleKey = "clients.channel.instagram"
            logo = .instagramLogo
        case .telegram:
            titleKey = "clients.channel.telegram"
            logo = .telegramLogo
        case .facebook:
            titleKey = "onlineBooking.network.facebook"
            logo = .facebookLogo
        case .whatsapp:
            titleKey = "clients.channel.whatsapp"
            logo = .whatsAppLogo
        case .viber:
            titleKey = "clients.channel.viber"
            logo = .viberLogo
        }

        placeholderKey = network.isPhone
            ? "onlineBooking.social.phonePlaceholder"
            : "onlineBooking.social.handlePlaceholder"
        keyboard = network.isPhone ? .phonePad : .asciiCapable
    }
}
