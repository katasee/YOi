import Foundation
import Observation

@MainActor
@Observable
final class MorningDigest {
    static let defaultTime = ClockTime(minutesOfDay: 480)

    private enum Key {
        static let isEnabled = "morningDigest.isEnabled"
        static let minutes = "morningDigest.minutes"
    }

    private enum Listener {
        case slots
        case plans
        case clients
    }

    private(set) var isEnabled: Bool
    private(set) var time: ClockTime
    private(set) var isDenied = false

    private var slots: [Slot]?
    private var plans: [PlanEvent]?
    private var clients: [Client]?
    private var failedListeners: Set<Listener> = []
    private var pendingWork: Task<Void, Never>?
    private let scheduler: NotificationScheduler
    private let slotRepository: SlotRepository
    private let eventRepository: EventRepository
    private let clientRepository: ClientRepository
    private let defaults: UserDefaults
    private let now: () -> Date

    init(
        scheduler: NotificationScheduler,
        slotRepository: SlotRepository,
        eventRepository: EventRepository,
        clientRepository: ClientRepository,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = { .now }
    ) {
        self.scheduler = scheduler
        self.slotRepository = slotRepository
        self.eventRepository = eventRepository
        self.clientRepository = clientRepository
        self.defaults = defaults
        self.now = now
        isEnabled = defaults.bool(forKey: Key.isEnabled)
        let minutes = defaults.object(forKey: Key.minutes) as? Int
        time = minutes.map { ClockTime(minutesOfDay: $0) } ?? Self.defaultTime
    }

    func enable() async {
        if await scheduler.access() == .notDetermined {
            _ = await scheduler.requestAccess()
        }

        guard await scheduler.access() == .granted else {
            isDenied = true
            save(isEnabled: false)
            return
        }

        isDenied = false
        save(isEnabled: true)
        rebuild()
    }

    func disable() {
        save(isEnabled: false)
        enqueue { await $0.removeDigests() }
    }

    func setTime(_ time: ClockTime) {
        self.time = time
        defaults.set(time.minutesOfDay, forKey: Key.minutes)
        rebuild()
    }

    func refreshAccess() async {
        switch await scheduler.access() {
        case .granted:
            isDenied = false
            rebuild()
        case .denied where isEnabled:
            isDenied = true
            disable()
        default:
            break
        }
    }

    func observe() async {
        await withDiscardingTaskGroup { group in
            group.addTask { @MainActor in
                await self.listen(.slots, to: self.slotRepository.observeSlots(), into: \.slots)
            }
            group.addTask { @MainActor in
                await self.listen(.plans, to: self.eventRepository.observeEvents(), into: \.plans)
            }
            group.addTask { @MainActor in
                await self.listen(.clients, to: self.clientRepository.observeClients(), into: \.clients)
            }
        }
        stop()
    }

    private func listen<Value>(
        _ listener: Listener,
        to stream: AsyncThrowingStream<Value, Error>,
        into keyPath: ReferenceWritableKeyPath<MorningDigest, Value?>
    ) async {
        do {
            for try await value in stream {
                self[keyPath: keyPath] = value
                failedListeners.remove(listener)
                rebuild()
            }
        } catch {
            failedListeners.insert(listener)
        }
    }

    private func rebuild() {
        guard isEnabled, failedListeners.isEmpty, let slots, let plans, let clients else { return }

        let time = time
        let notifications = DigestPlanner.days(
            slots: slots,
            plans: plans,
            clients: ClientDirectory(clients: clients, isLoaded: true),
            time: time,
            now: now()
        ).map { DigestNotification(day: $0, time: time) }

        enqueue { await $0.replaceDigests(with: notifications) }
    }

    private func enqueue(_ work: @escaping @Sendable (NotificationScheduler) async -> Void) {
        let previous = pendingWork
        previous?.cancel()
        pendingWork = Task { [scheduler] in
            await previous?.value

            guard Task.isCancelled == false else { return }

            await work(scheduler)
        }
    }

    private func stop() {
        slots = nil
        plans = nil
        clients = nil
        pendingWork?.cancel()
    }

    private func save(isEnabled: Bool) {
        self.isEnabled = isEnabled
        defaults.set(isEnabled, forKey: Key.isEnabled)
    }
}
