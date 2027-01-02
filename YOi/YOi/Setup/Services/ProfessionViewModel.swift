import Observation

@MainActor
@Observable
final class ProfessionViewModel {
    let tiles: [Profession]

    private(set) var usualServices: ServicesViewModel

    private var chosen: Profession?

    init(catalog: ProfessionCatalog?, currency: Currency) {
        tiles = catalog?.tiles ?? []
        usualServices = ServicesViewModel(profession: nil, currency: currency)
    }

    func choose(_ profession: Profession?) {
        guard profession != chosen else { return }

        chosen = profession
        usualServices = ServicesViewModel(profession: profession, currency: usualServices.currency)
    }
}
