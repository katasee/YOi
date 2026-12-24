import Foundation
import Testing
@testable import YOi

@MainActor
struct PlanActionsViewModelTests {
    private let now = TestDate.make(2026, 12, 10, 12)

    @Test func samePickIsNoChange() {
        let viewModel = makeViewModel()

        #expect(viewModel.hasPlanChanged == false)
        #expect(viewModel.changedPlan() == nil)
    }

    @Test func anotherTemplateChangesOnlyThePick() throws {
        let viewModel = makeViewModel()

        viewModel.selectTemplate("t2")

        let changed = try #require(viewModel.changedPlan())

        #expect(changed.id == "p")
        #expect(changed.date == "2026-12-12")
        #expect(changed.startTime == "14:00")
        #expect(changed.endTime == "15:00")
        #expect(changed.templateId == "t2")
        #expect(changed.emoji == "🦷")
        #expect(changed.name == "Стоматолог")
    }

    @Test func oneOffPlanStartsInOwnPlan() {
        let viewModel = makeViewModel(plan: plan(templateId: nil, emoji: "📌", name: "Лікар"))

        #expect(viewModel.ownPlan.name == "Лікар")
        #expect(viewModel.changedPlan() == nil)

        viewModel.ownPlan.name = "Стоматолог"

        #expect(viewModel.changedPlan()?.name == "Стоматолог")
    }

    @Test func deletedTemplateStaysAsAPinnedChip() throws {
        let viewModel = makeViewModel(plan: plan(templateId: "gone", emoji: "🎨", name: "Малювання"))

        let chip = try #require(viewModel.templateChips.first)

        #expect(chip.id == "gone")
        #expect(chip.isSelected)
    }

    @Test func startChangingPlanForgetsTheLastPick() {
        let viewModel = makeViewModel()

        viewModel.startChangingPlan()
        viewModel.selectTemplate("t2")
        viewModel.stopChangingPlan()
        viewModel.startChangingPlan()

        #expect(viewModel.hasPlanChanged == false)
    }

    @Test func unmovedPlanCannotReschedule() {
        let viewModel = makeViewModel()

        viewModel.startRescheduling()

        #expect(viewModel.move.movedPlan == nil)
        #expect(viewModel.canReschedule == false)
    }

    @Test func movedPlanKeepsItsIdAndLength() throws {
        let viewModel = makeViewModel()

        viewModel.startRescheduling()
        viewModel.move.times.start = ClockTime(minutesOfDay: 16 * 60)

        let moved = try #require(viewModel.move.movedPlan)

        #expect(moved.id == "p")
        #expect(moved.startTime == "16:00")
        #expect(moved.endTime == "17:00")
        #expect(viewModel.canReschedule)
    }

    @Test func moveIntoThePastIsNoMove() {
        let viewModel = makeViewModel()

        viewModel.startRescheduling()
        viewModel.move.day = TestDate.make(2026, 12, 10)
        viewModel.move.times.start = ClockTime(minutesOfDay: 9 * 60)
        viewModel.move.times.end = ClockTime(minutesOfDay: 11 * 60)

        #expect(viewModel.move.movedPlan == nil)
    }

    @Test func movingOverABookingBlocksAndOffersReplace() {
        let booked = Slot(
            id: "2026-12-13_1430",
            date: "2026-12-13",
            time: "14:30",
            clientId: "a"
        )
        let viewModel = makeViewModel(slots: [booked])

        viewModel.startRescheduling()
        viewModel.move.day = TestDate.make(2026, 12, 13)

        #expect(viewModel.canReschedule == false)
        #expect(viewModel.replacement?.windows == [ShownWindow(id: "2026-12-13_1430", isBooked: true)])
    }

    @Test func startReschedulingResetsTheMove() {
        let viewModel = makeViewModel()

        viewModel.startRescheduling()
        viewModel.move.day = TestDate.make(2026, 12, 13)
        viewModel.stopRescheduling()
        viewModel.startRescheduling()

        #expect(viewModel.move.movedPlan == nil)
    }

    private var templates: [EventTemplate] {
        [
            EventTemplate(id: "t1", emoji: "🧘", name: "Йога"),
            EventTemplate(id: "t2", emoji: "🦷", name: "Стоматолог")
        ]
    }

    private func makeViewModel(plan: PlanEvent? = nil, slots: [Slot] = []) -> PlanActionsViewModel {
        PlanActionsViewModel(
            plan: plan ?? self.plan(templateId: "t1", emoji: "🧘", name: "Йога"),
            templates: templates,
            plannedDays: [],
            slots: slots,
            now: now,
            directory: ClientDirectory(clients: [], isLoaded: true),
            currency: .pln
        )
    }

    private func plan(
        templateId: String?,
        emoji: String,
        name: String
    ) -> PlanEvent {
        PlanEvent(
            id: "p",
            date: "2026-12-12",
            startTime: "14:00",
            endTime: "15:00",
            templateId: templateId,
            emoji: emoji,
            name: name
        )
    }
}
