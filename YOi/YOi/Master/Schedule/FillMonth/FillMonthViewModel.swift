import Foundation
import Observation

@MainActor
@Observable
final class FillMonthViewModel: Identifiable {
    let id = UUID()

    var days: MonthDaySelection
    private(set) var isConfirmingReplace = false

    private var fillTimes = FillTimes()

    private let existingIds: Set<String>
    private let plans: [PlanEvent]
    private let now: Date
    private let slotRepository: SlotRepository

    init(
        month: Date,
        existing: [Slot],
        plans: [PlanEvent],
        eventDays: Set<String> = [],
        now: Date,
        slotRepository: SlotRepository
    ) {
        days = MonthDaySelection(
            month: month,
            now: now,
            markedDays: Set(existing.map(\.date)),
            eventDays: eventDays
        )
        existingIds = Set(existing.map { Slot.documentId(date: $0.date, time: $0.time) })
        self.plans = plans
        self.now = now
        self.slotRepository = slotRepository
    }

    var times: [TimeChipItem] {
        fillTimes.items
    }

    var newSlotCount: Int {
        missingSlots(now: now).count
    }

    var conflictNotice: ConflictNotice? {
        check.notice
    }

    var dayConflicts: [String: PlanConflict] {
        check.dayConflicts
    }

    var canAdd: Bool {
        newSlotCount > 0 && conflictNotice?.blocksConfirm != true
    }

    var replacement: WindowReplacement? {
        check.replacement
    }

    func startConfirmingReplace() {
        isConfirmingReplace = true
    }

    func stopConfirmingReplace() {
        isConfirmingReplace = false
    }

    func toggleTime(_ id: String) {
        fillTimes.toggle(id)
    }

    func addCustomTime(_ time: ClockTime) {
        fillTimes.addCustom(DateFormat.storageTime(minutesOfDay: time.minutesOfDay))
    }

    func removeCustomTime(_ id: String) {
        fillTimes.removeCustom(id)
    }

    func add(now: Date = .now) -> AddedNotice? {
        save(missingSlots(now: now))
    }

    func addReplacing(now: Date = .now) -> AddedNotice? {
        guard replacement != nil else { return nil }

        return save(missingSlots(now: now))
    }

    private func save(_ slots: [Slot]) -> AddedNotice? {
        guard slots.isEmpty == false else { return nil }

        do {
            try slotRepository.add(slots)
            return AddedNotice(kind: .windows, outcome: .saved(dates: slots.map(\.date)))
        } catch {
            return AddedNotice(kind: .windows, outcome: .failed)
        }
    }

    private var check: WindowPlanCheck {
        WindowPlanCheck(
            windows: missingSlots(now: now),
            plans: plans,
            selectedDayCount: days.selected.count,
            now: now
        )
    }

    private func missingSlots(now: Date) -> [Slot] {
        Slot.missing(
            days: days.selected,
            times: fillTimes.selected,
            existingIds: existingIds,
            now: now
        )
    }
}
