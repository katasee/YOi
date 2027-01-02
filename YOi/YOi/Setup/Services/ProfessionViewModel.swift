import Foundation
import Observation

@MainActor
@Observable
final class ProfessionViewModel {
    let tiles: [Profession]
    var query = ""

    private(set) var usualServices: ServicesViewModel

    private let others: [Profession]
    private var chosen: Profession?

    init(catalog: ProfessionCatalog?, currency: Currency) {
        tiles = catalog?.tiles ?? []
        others = catalog?.others ?? []
        usualServices = ServicesViewModel(profession: nil, currency: currency)
    }

    var found: [Profession] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.isEmpty == false else { return others }

        return (tiles + others).filter { profession in
            ([profession.name] + profession.services).contains { $0.localizedStandardContains(text) }
        }
    }

    func choose(_ profession: Profession?) {
        guard profession != chosen else { return }

        chosen = profession
        usualServices = ServicesViewModel(profession: profession, currency: usualServices.currency)
    }
}
