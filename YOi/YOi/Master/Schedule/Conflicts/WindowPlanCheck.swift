import Foundation

struct WindowPlanCheck {
    let conflicts: [WindowConflict]
    private let selectedDayCount: Int

    init(
        windows: [Slot],
        plans: [PlanEvent],
        selectedDayCount: Int,
        now: Date
    ) {
        conflicts = WindowConflict.find(
            windows: windows,
            plans: plans,
            now: now
        )
        self.selectedDayCount = selectedDayCount
    }

    var dayConflicts: [String: PlanConflict] {
        WindowConflict.worstLevels(conflicts, by: \.window.date)
    }

    var replacement: WindowReplacement? {
        guard selectedDayCount == 1 else { return nil }

        return WindowReplacement(conflicts)
    }

    func notice(warnings: [ConflictEntry] = []) -> ConflictNotice? {
        ConflictNotice(conflicts, subject: .window, warnings: warnings)
    }
}
