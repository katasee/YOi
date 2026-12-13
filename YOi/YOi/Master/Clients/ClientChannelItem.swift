import SwiftUI

struct ClientChannelItem {
    let titleKey: LocalizedStringKey
    let logo: ImageResource

    init(network: ClientNetwork) {
        switch network {
        case .instagram:
            titleKey = "clients.channel.instagram"
            logo = .instagramLogo
        case .telegram:
            titleKey = "clients.channel.telegram"
            logo = .telegramLogo
        }
    }

    init(messenger: ClientMessenger) {
        switch messenger {
        case .whatsapp:
            titleKey = "clients.channel.whatsapp"
            logo = .whatsAppLogo
        case .viber:
            titleKey = "clients.channel.viber"
            logo = .viberLogo
        case .telegram:
            self = ClientChannelItem(network: .telegram)
        }
    }

    static func fieldLabelKey(for network: ClientNetwork) -> LocalizedStringKey {
        switch network {
        case .instagram: "clients.form.instagram.label"
        case .telegram: "clients.form.telegram.label"
        }
    }
}
