import Foundation
import Testing
@testable import YOi

@MainActor
struct AddPlanViewModelTests {
    private let now = TestDate.make(2026, 12, 10, 12)

    @Test func singleDayStartsSelected() {
        let viewModel = makeViewModel(day: TestDate.make(2026, 12, 12))

        #expect(viewModel.days.selected == ["2026-12-12"])
        #expect(viewModel.isSingleDay)
    }

    @Test func noPickNoPlans() {
        let viewModel = makeViewModel(day: TestDate.make(2026, 12, 12))

        #expect(viewModel.canAdd == false)
        #expect(viewModel.makePlans().isEmpty)
    }

    @Test func makePlansOnePerDayInOrder() {
        let viewModel = makeViewModel()
        viewModel.selectTemplate("t1")
        viewModel.days.toggleDay("2026-12-13")
        viewModel.days.toggleDay("2026-12-12")

        let plans = viewModel.makePlans()

        #expect(plans.map(\.date) == ["2026-12-12", "2026-12-13"])
        #expect(plans.allSatisfy { $0.startTime == "10:00" && $0.endTime == "11:00" })
        #expect(plans.allSatisfy { $0.templateId == "t1" && $0.emoji == "🧘" && $0.name == "Йога" })
    }

    @Test func ownPlanTakesTheTrimmedName() {
        let viewModel = makeViewModel(day: TestDate.make(2026, 12, 12))
        viewModel.ownPlan.name = "  Лікар "

        let plans = viewModel.makePlans()

        #expect(plans.count == 1)
        #expect(plans.first?.templateId == nil)
        #expect(plans.first?.name == "Лікар")

        viewModel.selectTemplate("t1")

        #expect(viewModel.ownPlan.name == "")
    }

    @Test func endBeforeStartBlocks() {
        let viewModel = makeViewModel(day: TestDate.make(2026, 12, 12))
        viewModel.selectTemplate("t1")
        viewModel.times.end = ClockTime(minutesOfDay: 10 * 60)

        #expect(viewModel.canAdd == false)
        #expect(viewModel.makePlans().isEmpty)
    }

    @Test func overlapOnOneDayOffersReplace() {
        let viewModel = makeViewModel(
            day: TestDate.make(2026, 12, 12),
            slots: [window("2026-12-12", "10:30")]
        )
        viewModel.selectTemplate("t1")

        #expect(viewModel.canAdd == false)
        #expect(viewModel.dayConflicts["2026-12-12"] == .overlap)
        #expect(viewModel.replacement?.windows == [ShownWindow(id: "2026-12-12_1030", isBooked: false)])
        #expect(viewModel.replacingPlans().count == 1)
    }

    @Test func severalDaysOfferNoReplace() {
        let viewModel = makeViewModel(
            day: TestDate.make(2026, 12, 12),
            slots: [window("2026-12-12", "10:30")]
        )
        viewModel.selectTemplate("t1")
        viewModel.days.toggleDay("2026-12-13")

        #expect(viewModel.replacement == nil)
        #expect(viewModel.replacingPlans().isEmpty)
    }

    @Test func nearWindowDoesNotBlock() {
        let viewModel = makeViewModel(
            day: TestDate.make(2026, 12, 12),
            slots: [window("2026-12-12", "09:30")]
        )
        viewModel.selectTemplate("t1")

        #expect(viewModel.conflictNotice?.level == .near)
        #expect(viewModel.canAdd)
    }

    private var templates: [EventTemplate] {
        [
            EventTemplate(id: "t1", emoji: "🧘", name: "Йога"),
            EventTemplate(id: "t2", emoji: "🦷", name: "Стоматолог")
        ]
    }

    private func makeViewModel() -> AddPlanViewModel {
        AddPlanViewModel(
            month: now,
            templates: templates,
            plannedDays: [],
            slots: [],
            now: now,
            directory: ClientDirectory(clients: [], isLoaded: true),
            currency: .pln
        )
    }

    private func makeViewModel(day: Date, slots: [Slot] = []) -> AddPlanViewModel {
        AddPlanViewModel(
            day: day,
            templates: templates,
            plannedDays: [],
            slots: slots,
            now: now,
            directory: ClientDirectory(clients: [], isLoaded: true),
            currency: .pln
        )
    }

    private func window(_ date: String, _ time: String) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time
        )
    }
}
