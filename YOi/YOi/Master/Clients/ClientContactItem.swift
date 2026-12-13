import SwiftUI

struct ClientContactItem {
    let titleKey: LocalizedStringKey
    let systemImage: String

    init(contact: ClientContact) {
        switch contact {
        case .instagramProfile:
            titleKey = "clients.contact.instagramProfile"
            systemImage = ClientChannelItem(network: .instagram).systemImage
        case .telegramProfile:
            titleKey = "clients.contact.telegramProfile"
            systemImage = ClientChannelItem(network: .telegram).systemImage
        case .whatsapp:
            titleKey = "clients.contact.whatsapp"
            systemImage = ClientChannelItem(messenger: .whatsapp).systemImage
        case .viber:
            titleKey = "clients.contact.viber"
            systemImage = ClientChannelItem(messenger: .viber).systemImage
        case .telegram:
            titleKey = "clients.contact.telegram"
            systemImage = ClientChannelItem(messenger: .telegram).systemImage
        case .call:
            titleKey = "clients.contact.call"
            systemImage = "phone"
        case .sms:
            titleKey = "clients.contact.sms"
            systemImage = "message"
        }
    }
}
