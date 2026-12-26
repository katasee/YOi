import Observation

@MainActor
@Observable
final class RefusalAlerts {
    var isPresented = false {
        didSet {
            guard oldValue, isPresented == false else { return }

            showWhenGathered()
        }
    }

    private(set) var notice: RefusalNotice?

    private var pending: [RefusedChange] = []
    private var isGathering = false
    private var openPopups = 0
    @ObservationIgnored private var gathering: Task<Void, Never>?

    private let slotRepository: SlotRepository
    private let gatheringTime: Duration

    init(slotRepository: SlotRepository, gatheringTime: Duration = .seconds(1)) {
        self.slotRepository = slotRepository
        self.gatheringTime = gatheringTime
    }

    func observe() async {
        for await change in slotRepository.refusedChanges() {
            pending.removeAll { $0.date == change.date && $0.time == change.time }
            pending.append(change)
            showWhenGathered()
        }
    }

    func popupPresenceChanged(_ isOpen: Bool) {
        openPopups = max(openPopups + (isOpen ? 1 : -1), 0)
        showIfIdle()
    }

    private func showWhenGathered() {
        gathering?.cancel()
        isGathering = true

        gathering = Task { [weak self, gatheringTime] in
            guard (try? await Task.sleep(for: gatheringTime)) != nil else { return }

            self?.finishGathering()
        }
    }

    private func finishGathering() {
        isGathering = false
        showIfIdle()
    }

    private func showIfIdle() {
        guard
            isGathering == false,
            isPresented == false,
            openPopups == 0,
            pending.isEmpty == false
        else { return }

        notice = RefusalNotice(pending)
        pending = []
        isPresented = true
    }
}
