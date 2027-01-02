import Foundation
import Observation

@MainActor
@Observable
final class ServicesViewModel {
    enum Source {
        case bookings
        case profession
        case own
    }

    var services: [ImportedService]
    var currency: Currency

    let source: Source

    init(services: [ImportedService], currency: Currency) {
        self.services = services
        self.currency = currency
        source = .bookings
    }

    init(profession: Profession?, currency: Currency) {
        self.currency = currency

        if let profession, profession.services.isEmpty == false {
            source = .profession
            services = profession.services.enumerated().map { index, name in
                ImportedService(
                    name: name,
                    emoji: profession.emoji,
                    isKept: index < profession.preselected
                )
            }
        } else {
            source = .own
            services = [ImportedService(name: "", isAdded: true)]
        }
    }

    var canContinue: Bool {
        services.allSatisfy(\.isReady)
    }

    var canAdd: Bool {
        services.contains(where: \.isBlank) == false
    }

    func addEmpty() -> UUID {
        let service = ImportedService(name: "", isAdded: true)
        services.append(service)
        return service.id
    }
}
