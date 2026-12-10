import Foundation
import Testing
@testable import YOi

@MainActor
struct FillMonthViewModelTests {
    private let now = TestDate.make(2026, 12, 10, 12)

    @Test func addWritesOnlyMissingWindows() throws {
        let booked = slot("2026-12-11", "10:00", client: "a")
        let repository = FakeSlotRepository(slots: [booked])
        let viewModel = makeViewModel(existing: [booked], slotRepository: repository)

        select(days: ["2026-12-11", "2026-12-12"], times: ["10:00", "11:00"], in: viewModel)

        #expect(viewModel.newSlotCount == 3)

        let notice = try #require(viewModel.add(now: now))

        #expect(notice.kind == .windows)
        #expect(savedDates(notice).count == 3)
        #expect(repository.slots.count == 4)
        #expect(repository.slots.first { $0.id == booked.id }?.clientId == "a")
    }

    @Test func pastHoursTodayAreSkipped() {
        let viewModel = makeViewModel(slotRepository: FakeSlotRepository())

        select(days: ["2026-12-10"], times: ["10:00", "13:00"], in: viewModel)

        #expect(viewModel.newSlotCount == 1)
    }

    @Test func nothingNewAddsNothing() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(slotRepository: repository)

        select(days: ["2026-12-11"], times: [], in: viewModel)

        #expect(viewModel.canAdd == false)
        #expect(viewModel.add(now: now) == nil)
        #expect(repository.slots.isEmpty)
    }

    @Test func failedAddSaysFailed() {
        let repository = FakeSlotRepository()
        repository.failsWrites = true
        let viewModel = makeViewModel(slotRepository: repository)

        select(days: ["2026-12-11"], times: ["10:00"], in: viewModel)

        #expect(viewModel.add(now: now) == AddedNotice(kind: .windows, outcome: .failed))
        #expect(repository.slots.isEmpty)
    }

    @Test func overlapOnOneDayOffersReplace() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(
            plans: [plan("10:00", "12:00")],
            slotRepository: repository
        )

        select(days: ["2026-12-12"], times: ["11:00"], in: viewModel)

        #expect(viewModel.canAdd == false)
        #expect(viewModel.dayConflicts == ["2026-12-12": .overlap])
        #expect(viewModel.addReplacing(now: now) == AddedNotice(kind: .windows, outcome: .saved(dates: ["2026-12-12"])))
        #expect(repository.slots.map(\.id) == ["2026-12-12_1100"])
    }

    @Test func withoutReplacementAddReplacingWritesNothing() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(slotRepository: repository)

        select(days: ["2026-12-12"], times: ["11:00"], in: viewModel)

        #expect(viewModel.replacement == nil)
        #expect(viewModel.addReplacing(now: now) == nil)
        #expect(repository.slots.isEmpty)
    }

    @Test func customTimeIsSelectedAndRemovable() throws {
        let viewModel = makeViewModel(slotRepository: FakeSlotRepository())

        viewModel.addCustomTime(ClockTime(minutesOfDay: 10 * 60 + 15))

        let custom = try #require(viewModel.times.first { $0.id == "10:15" })

        #expect(custom.isSelected)
        #expect(custom.isCustom)

        viewModel.removeCustomTime("10:15")

        #expect(viewModel.times.contains { $0.id == "10:15" } == false)

        viewModel.addCustomTime(ClockTime(minutesOfDay: 10 * 60))

        let hour = try #require(viewModel.times.first { $0.id == "10:00" })

        #expect(hour.isSelected)
        #expect(hour.isCustom == false)
    }

    private func makeViewModel(
        existing: [Slot] = [],
        plans: [PlanEvent] = [],
        slotRepository: FakeSlotRepository
    ) -> FillMonthViewModel {
        FillMonthViewModel(
            month: now,
            existing: existing,
            plans: plans,
            now: now,
            slotRepository: slotRepository
        )
    }

    private func select(
        days: [String],
        times: [String],
        in viewModel: FillMonthViewModel
    ) {
        days.forEach { viewModel.days.toggleDay($0) }
        times.forEach(viewModel.toggleTime)
    }

    private func savedDates(_ notice: AddedNotice) -> [String] {
        if case .saved(let dates) = notice.outcome { dates } else { [] }
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String
    ) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time,
            clientId: client
        )
    }

    private func plan(_ start: String, _ end: String) -> PlanEvent {
        PlanEvent(
            id: "p",
            date: "2026-12-12",
            startTime: start,
            endTime: end,
            emoji: "🧘",
            name: "Йога"
        )
    }
}
