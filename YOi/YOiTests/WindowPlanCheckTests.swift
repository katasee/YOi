import Foundation
import Testing
@testable import YOi

struct WindowPlanCheckTests {
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func replacementOnlyForOneDay() {
        let windows = [Slot(date: "2026-12-14", time: "09:00")]

        #expect(check(windows, selectedDayCount: 1).replacement != nil)
        #expect(check(windows, selectedDayCount: 2).replacement == nil)
    }

    @Test func dayConflictsKeepTheWorstLevel() {
        let windows = [
            Slot(date: "2026-12-14", time: "08:30"),
            Slot(date: "2026-12-14", time: "09:00")
        ]

        #expect(check(windows).dayConflicts == ["2026-12-14": .overlap])
    }

    @Test func nearWindowIsANearNotice() {
        let notice = check([Slot(date: "2026-12-14", time: "08:30")]).notice

        #expect(notice?.level == .near)
        #expect(notice?.blocksConfirm == false)
    }

    @Test func overlapBlocks() {
        #expect(check([Slot(date: "2026-12-14", time: "09:00")]).notice?.blocksConfirm == true)
    }

    @Test func noConflictsNoNotice() {
        #expect(check([Slot(date: "2026-12-14", time: "12:00")]).notice == nil)
    }

    private var plan: PlanEvent {
        PlanEvent(
            id: "boxing",
            date: "2026-12-14",
            startTime: "09:00",
            endTime: "10:00",
            templateId: nil,
            emoji: "🥊",
            name: "Бокс"
        )
    }

    private func check(_ windows: [Slot], selectedDayCount: Int = 1) -> WindowPlanCheck {
        WindowPlanCheck(
            windows: windows,
            plans: [plan],
            selectedDayCount: selectedDayCount,
            now: now
        )
    }
}
