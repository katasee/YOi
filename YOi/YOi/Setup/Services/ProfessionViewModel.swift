import Observation

@MainActor
@Observable
final class ProfessionViewModel {
    let professions: [Profession]
    var selectedIndex = 0

    private(set) var usualServices: ServicesViewModel

    private var confirmed: Profession?

    init(professions: [Profession], currency: Currency) {
        self.professions = professions
        confirmed = professions.first
        usualServices = ServicesViewModel(profession: professions.first, currency: currency)
    }

    var selected: Profession? {
        professions.indices.contains(selectedIndex) ? professions[selectedIndex] : nil
    }

    func confirm() {
        guard selected != confirmed else { return }

        confirmed = selected
        usualServices = ServicesViewModel(profession: selected, currency: usualServices.currency)
    }
}
