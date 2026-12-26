import Foundation
import Testing
@testable import YOi

@MainActor
struct RegularBookingViewModelTests {
    private let day = TestDate.make(2026, 12, 7)
    private let now = TestDate.make(2026, 12, 6, 12)

    @Test func preselectsPopupDayAndTime() throws {
        let viewModel = makeViewModel(time: "09:00")
        let item = try #require(viewModel.times.first { $0.id == "09:00" })

        #expect(viewModel.days.selected == ["2026-12-07"])
        #expect(item.isSelected)
        #expect(item.isCustom == false)
        #expect(viewModel.bookingCount == 1)
        #expect(viewModel.canBook)
    }

    @Test func offGridTimeBecomesSelectedCustomChip() throws {
        let viewModel = makeViewModel(time: "09:30")
        let item = try #require(viewModel.times.first { $0.id == "09:30" })

        #expect(item.isSelected)
        #expect(item.isCustom)
    }

    @Test func noTimeSelectsOnlyTheDay() {
        let viewModel = makeViewModel(time: nil)

        #expect(viewModel.days.selected == ["2026-12-07"])
        #expect(viewModel.times.contains { $0.isSelected } == false)
        #expect(viewModel.bookingCount == 0)
    }

    @Test func weekdayAndSecondHourMultiply() {
        let viewModel = makeViewModel(time: "09:00")

        viewModel.days.toggleWeekday(MonthGrid.column(of: day))
        viewModel.toggleTime("18:00")

        #expect(viewModel.days.selected == ["2026-12-07", "2026-12-14", "2026-12-21", "2026-12-28"])
        #expect(viewModel.bookingCount == 8)
    }

    @Test func passedHourTodayCountsLikeQuickAdd() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(
            time: "09:00",
            repository: repository,
            now: TestDate.make(2026, 12, 7, 10)
        )

        #expect(viewModel.bookingCount == 1)
        #expect(viewModel.canBook)

        _ = viewModel.book(now: TestDate.make(2026, 12, 7, 10))

        #expect(repository.slots.map(\.date) == ["2026-12-07"])
    }

    @Test func nextMonthClearsDays() {
        let viewModel = makeViewModel(time: "09:00")

        viewModel.days.showNext()

        #expect(viewModel.bookingCount == 0)
    }

    @Test func subtitleWithService() {
        let viewModel = makeViewModel(time: "09:00", guestName: "Аня Коваль", serviceName: "Персональне")

        #expect(viewModel.subtitle == "Аня Коваль · Персональне")
    }

    @Test func subtitleWithoutService() {
        let viewModel = makeViewModel(time: "09:00", guestName: "мама", serviceName: nil)

        #expect(viewModel.subtitle == "мама")
    }

    @Test func bookedTimeIsNamedAndOffersReplace() throws {
        let viewModel = makeViewModel(time: "09:00", slots: [slot("2026-12-14", "09:00", client: "olena")])
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        guard case .taken(let entries) = try #require(viewModel.conflictNotice) else {
            Issue.record("expected a taken notice")
            return
        }

        let replacement = try #require(viewModel.replacement)

        #expect(viewModel.bookingCount == 3)
        #expect(entries.count == 1)
        #expect(entries.first?.text.contains("Олена") == true)
        #expect(viewModel.dayConflicts["2026-12-14"] == .overlap)
        #expect(replacement.entries.count == 1)
        #expect(replacement.entries.first?.text.contains("Олена") == true)
        #expect(replacement.plans == nil)
    }

    @Test func takenTimeHidesNearPlans() {
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [slot("2026-12-14", "09:00", client: "olena")],
            plans: [plan("2026-12-07", "09:30", "11:00")]
        )
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        #expect(isTaken(viewModel.conflictNotice))
        #expect(viewModel.dayConflicts["2026-12-07"] == .near)
    }

    @Test func planOverlapWinsOverTaken() {
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [slot("2026-12-14", "09:00", client: "olena")],
            plans: [plan("2026-12-28", "09:00", "10:00")]
        )
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        #expect(isTaken(viewModel.conflictNotice) == false)
        #expect(viewModel.conflictNotice?.blocksConfirm == true)
        #expect(viewModel.replacement == nil)
    }

    @Test func ownBookingIsTakenToo() {
        let viewModel = makeViewModel(time: "09:00", slots: [slot("2026-12-14", "09:00", client: "anya")])
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        #expect(viewModel.bookingCount == 3)
        #expect(viewModel.replacement != nil)
    }

    @Test func replaceOverwritesTakenBooking() throws {
        let taken = slot("2026-12-14", "09:00", client: "olena")
        let repository = FakeSlotRepository(slots: [taken])
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [taken],
            repository: repository
        )
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        let notice = viewModel.bookReplacing(now: now)
        let replaced = try #require(repository.slots.first { $0.date == "2026-12-14" })

        #expect(notice == AddedNotice(kind: .bookings, outcome: .saved(dates: ["2026-12-07", "2026-12-14", "2026-12-21", "2026-12-28"])))
        #expect(repository.slots.count == 4)
        #expect(replaced.clientId == "anya")
        #expect(replaced.serviceName == "Персональне")
    }

    @Test func replaceOverwritesAnOnlineBookingSheSaw() {
        let taken = online(slot("2026-12-07", "09:00", client: "olena"))
        let repository = FakeSlotRepository(slots: [taken])
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [taken],
            repository: repository
        )

        _ = viewModel.bookReplacing(now: now)

        #expect(repository.slots.map(\.clientId) == ["anya"])
    }

    @Test func windowTakenOnlineMeanwhileKeepsItsBooking() {
        let repository = FakeSlotRepository(slots: [online(slot("2026-12-14", "09:00", client: "olena"))])
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [slot("2026-12-14", "09:00")],
            repository: repository
        )
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        _ = viewModel.book(now: now)

        let clients = Dictionary(uniqueKeysWithValues: repository.slots.map { ($0.date, $0.clientId) })

        #expect(clients == ["2026-12-07": "anya", "2026-12-14": "olena", "2026-12-21": "anya", "2026-12-28": "anya"])
    }

    @Test func takenTimeAndPlanOnOneDayReplaceBoth() throws {
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [slot("2026-12-07", "09:00", client: "olena")],
            plans: [plan("2026-12-07", "10:00", "11:00")]
        )
        viewModel.toggleTime("10:00")

        let replacement = try #require(viewModel.replacement)

        #expect(replacement.entries.count == 2)
        #expect(replacement.plans != nil)
    }

    @Test func freeWindowIsBookedInPlace() throws {
        let free = slot("2026-12-21", "09:00")
        let repository = FakeSlotRepository(slots: [free])
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [free],
            repository: repository
        )
        viewModel.days.toggleDay("2026-12-07")
        viewModel.days.toggleDay("2026-12-21")

        _ = viewModel.book(now: now)

        let booked = try #require(repository.slots.first)

        #expect(repository.slots.count == 1)
        #expect(booked.clientId == "anya")
        #expect(booked.serviceName == "Персональне")
    }

    @Test func bookWritesEveryDayAndHour() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(time: "09:00", repository: repository)
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))
        viewModel.toggleTime("18:00")

        let notice = viewModel.book(now: now)
        let dates = ["2026-12-07", "2026-12-07", "2026-12-14", "2026-12-14", "2026-12-21", "2026-12-21", "2026-12-28", "2026-12-28"]

        #expect(notice == AddedNotice(kind: .bookings, outcome: .saved(dates: dates)))
        #expect(repository.slots.count == 8)
        #expect(repository.slots.allSatisfy { $0.clientId == "anya" && $0.serviceName == "Персональне" })
    }

    @Test func planOverlapBlocks() {
        let repository = FakeSlotRepository()
        let viewModel = makeViewModel(
            time: "09:00",
            plans: [plan("2026-12-28", "09:00", "10:00")],
            repository: repository
        )
        viewModel.days.toggleWeekday(MonthGrid.column(of: day))

        #expect(viewModel.conflictNotice?.blocksConfirm == true)
        #expect(viewModel.canBook == false)
        #expect(viewModel.dayConflicts["2026-12-28"] == .overlap)
        #expect(viewModel.replacement == nil)

        viewModel.days.toggleWeekday(MonthGrid.column(of: day))
        viewModel.days.toggleDay("2026-12-28")
        _ = viewModel.bookReplacing(now: now)

        #expect(viewModel.replacement != nil)
        #expect(repository.slots.count == 1)
    }

    @Test func nearPlanWarnsWithoutBlocking() {
        let viewModel = makeViewModel(time: "09:00", plans: [plan("2026-12-07", "09:30", "11:00")])

        #expect(viewModel.conflictNotice?.level == .near)
        #expect(viewModel.canBook)
    }

    @Test func freeWindowOverlappingAPlanDoesNotBlock() {
        let viewModel = makeViewModel(
            time: "09:00",
            slots: [slot("2026-12-07", "09:00")],
            plans: [plan("2026-12-07", "09:00", "10:00")]
        )

        #expect(viewModel.conflictNotice == nil)
        #expect(viewModel.canBook)
    }

    @Test func failedWriteReportsFailure() {
        let repository = FakeSlotRepository()
        repository.failsWrites = true
        let viewModel = makeViewModel(time: "09:00", repository: repository)

        #expect(viewModel.book(now: now)?.outcome == .failed)
        #expect(repository.slots.isEmpty)
    }

    private var clients: [Client] {
        [
            Client(id: "anya", name: "Аня Коваль", createdAt: now),
            Client(id: "olena", name: "Олена", createdAt: now)
        ]
    }

    private func isTaken(_ notice: ConflictNotice?) -> Bool {
        if case .taken = notice { true } else { false }
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String? = nil
    ) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time,
            clientId: client
        )
    }

    private func online(_ slot: Slot) -> Slot {
        var slot = slot
        slot.bookedOnline = true

        return slot
    }

    private func plan(
        _ date: String,
        _ start: String,
        _ end: String
    ) -> PlanEvent {
        PlanEvent(
            id: "\(date)_\(start)",
            date: date,
            startTime: start,
            endTime: end,
            templateId: nil,
            emoji: "🥊",
            name: "Бокс"
        )
    }

    private func makeViewModel(
        time: String?,
        guestName: String = "Аня Коваль",
        serviceName: String? = "Персональне",
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        repository: FakeSlotRepository = FakeSlotRepository(),
        now: Date = TestDate.make(2026, 12, 6, 12)
    ) -> RegularBookingViewModel {
        RegularBookingViewModel(
            day: day,
            time: time,
            booking: SlotBooking(
                guest: .client(id: "anya"),
                service: serviceName.map { Service(id: "personal", name: $0, price: 300) }
            ),
            guestName: guestName,
            context: BookingContext(
                slots: slots,
                plans: plans,
                directory: ClientDirectory(clients: clients, isLoaded: true)
            ),
            now: now,
            slotRepository: repository
        )
    }
}
