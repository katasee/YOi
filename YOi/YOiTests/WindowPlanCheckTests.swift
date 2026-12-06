import Foundation
import Testing
@testable import YOi

struct WindowPlanCheckTests {
    private let now = TestDate.make(2026, 12, 6, 12)
    private let warning = ConflictEntry(id: "taken", text: "taken")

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

    @Test func warningsJoinNearLines() throws {
        let notice = check([Slot(date: "2026-12-14", time: "08:30")]).notice(warnings: [warning])

        guard case .near(let entries) = try #require(notice) else {
            Issue.record("expected a near notice")
            return
        }

        #expect(entries.count == 2)
        #expect(entries.first == warning)
    }

    @Test func overlapWinsOverWarnings() throws {
        let notice = try #require(check([Slot(date: "2026-12-14", time: "09:00")]).notice(warnings: [warning]))

        #expect(notice.blocksConfirm)
    }

    @Test func warningAloneIsANotice() {
        #expect(check([]).notice(warnings: [warning]) == .near([warning]))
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
