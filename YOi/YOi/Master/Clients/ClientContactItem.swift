import SwiftUI

struct ClientContactItem {
    let titleKey: LocalizedStringKey
    let icon: IconSource

    init(contact: ClientContact) {
        switch contact {
        case .instagramProfile:
            titleKey = "clients.contact.instagramProfile"
            icon = .asset(ClientChannelItem(network: .instagram).logo)
        case .telegramProfile:
            titleKey = "clients.contact.telegramProfile"
            icon = .asset(ClientChannelItem(network: .telegram).logo)
        case .whatsapp:
            titleKey = "clients.contact.whatsapp"
            icon = .asset(ClientChannelItem(messenger: .whatsapp).logo)
        case .viber:
            titleKey = "clients.contact.viber"
            icon = .asset(ClientChannelItem(messenger: .viber).logo)
        case .telegram:
            titleKey = "clients.contact.telegram"
            icon = .asset(ClientChannelItem(messenger: .telegram).logo)
        case .call:
            titleKey = "clients.contact.call"
            icon = .symbol("phone")
        case .sms:
            titleKey = "clients.contact.sms"
            icon = .symbol("message")
        }
    }
}
