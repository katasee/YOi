import Observation

@MainActor
@Observable
final class ProfessionViewModel {
    static let otherId = "other"

    let professions: [Profession]

    private(set) var selectedIds: Set<String> = []
    private(set) var usualServices: ServicesViewModel

    private var confirmedIds: Set<String> = []

    init(professions: [Profession], currency: Currency) {
        self.professions = professions
        usualServices = ServicesViewModel(
            professions: [],
            addsOwn: true,
            currency: currency
        )
    }

    var canContinue: Bool {
        selectedIds.isEmpty == false
    }

    func toggle(_ id: String) {
        if selectedIds.remove(id) == nil {
            selectedIds.insert(id)
        }
    }

    func confirm() {
        guard selectedIds != confirmedIds else { return }

        confirmedIds = selectedIds
        usualServices = ServicesViewModel(
            professions: professions.filter { selectedIds.contains($0.id) },
            addsOwn: selectedIds.contains(Self.otherId),
            currency: usualServices.currency,
            changed: usualServices.changed
        )
    }
}
