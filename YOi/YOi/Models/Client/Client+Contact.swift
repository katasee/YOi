import Foundation

extension Client {
    var contacts: [ClientContact] {
        var contacts: [ClientContact] = []

        if let profile = profileContact {
            contacts.append(profile)
        }

        if let phone = dialablePhone {
            contacts += messengerContacts(phone: phone)
            contacts += [.call(phone: phone), .sms(phone: phone)]
        }

        return contacts
    }

    private var profileContact: ClientContact? {
        guard let handle = handle?.normalized, handle.value.isEmpty == false else { return nil }

        return switch handle.network {
        case .instagram: .instagramProfile(handle: handle.value)
        case .telegram: .telegramProfile(username: handle.value)
        }
    }

    private func messengerContacts(phone: String) -> [ClientContact] {
        reachableMessengers.compactMap { messenger in
            switch messenger {
            case .whatsapp: .whatsapp(phone: phone)
            case .viber: .viber(phone: phone)
            case .telegram: handle?.network == .telegram ? nil : .telegram(phone: phone)
            }
        }
    }

    private var dialablePhone: String? {
        guard let phone else { return nil }

        let dialable = phone.filter { $0.isNumber || $0 == "+" }

        return dialable.contains(where: \.isNumber) ? dialable : nil
    }
}
