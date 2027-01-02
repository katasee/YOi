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

    private let usual: [ImportedService]

    init(services: [ImportedService], currency: Currency) {
        self.services = services
        self.currency = currency
        source = .bookings
        usual = []
    }

    init(
        professions: [Profession],
        addsOwn: Bool,
        currency: Currency,
        changed: [ImportedService] = []
    ) {
        usual = Self.services(of: professions)
        let offered = usual.map { service in
            changed.first { $0.name == service.name } ?? service
        }
        var own = changed.filter { service in
            service.isAdded && service.isBlank == false && offered.contains { $0.id == service.id } == false
        }

        if addsOwn, own.isEmpty, offered.contains(where: \.isAdded) == false {
            own = [ImportedService(name: "", isAdded: true)]
        }

        self.currency = currency
        services = offered + own
        source = offered.isEmpty ? .own : .profession
    }

    private static func services(of professions: [Profession]) -> [ImportedService] {
        let all = professions.flatMap { profession in
            profession.services.enumerated().map { index, name in
                ImportedService(
                    name: name,
                    emoji: profession.emoji,
                    isKept: index < profession.preselected
                )
            }
        }
        var names: Set<String> = []

        return (all.filter(\.isKept) + all.filter { $0.isKept == false })
            .filter { names.insert($0.name).inserted }
    }

    var changed: [ImportedService] {
        services.filter { service in
            service.isAdded || service.price != nil || usual.contains {
                $0.name == service.name && $0.isKept != service.isKept
            }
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
