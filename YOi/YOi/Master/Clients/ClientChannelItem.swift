import SwiftUI

struct ClientChannelItem {
    let titleKey: LocalizedStringKey
    let systemImage: String

    init(network: ClientNetwork) {
        switch network {
        case .instagram:
            titleKey = "clients.channel.instagram"
            systemImage = "camera"
        case .telegram:
            titleKey = "clients.channel.telegram"
            systemImage = "paperplane"
        }
    }

    init(messenger: ClientMessenger) {
        switch messenger {
        case .whatsapp:
            titleKey = "clients.channel.whatsapp"
            systemImage = "phone.bubble"
        case .viber:
            titleKey = "clients.channel.viber"
            systemImage = "bubble.left.and.bubble.right"
        case .telegram:
            titleKey = "clients.channel.telegram"
            systemImage = "paperplane"
        }
    }

    static func fieldLabelKey(for network: ClientNetwork) -> LocalizedStringKey {
        switch network {
        case .instagram: "clients.form.instagram.label"
        case .telegram: "clients.form.telegram.label"
        }
    }
}
