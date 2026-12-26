import Foundation
import Testing
@testable import YOi

@MainActor
struct BookingActionsViewModelTests {
    private let now = TestDate.make(2026, 12, 10, 12)

    @Test func saveServiceRebooksWithTheNewService() throws {
        let repository = FakeSlotRepository(slots: [booked])
        let viewModel = makeViewModel(slot: booked, slotRepository: repository)

        viewModel.toggleService("s2")
        viewModel.saveService()

        let stored = try #require(repository.slots.first)

        #expect(stored.clientId == "a")
        #expect(stored.serviceId == "s2")
        #expect(stored.serviceName == "Педикюр")
        #expect(stored.servicePrice == 700)
    }

    @Test func changedServiceOfAnOnlineBookingIsSaved() {
        let repository = FakeSlotRepository(slots: [online(booked)])
        let viewModel = makeViewModel(slot: online(booked), slotRepository: repository)

        viewModel.toggleService("s2")
        viewModel.saveService()

        #expect(repository.slots.first?.serviceId == "s2")
    }

    @Test func unchangedServiceWritesNothing() {
        let repository = FakeSlotRepository(slots: [booked])
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            slotRepository: repository,
            toastCenter: toastCenter
        )

        viewModel.saveService()

        #expect(viewModel.hasServiceChanged == false)
        #expect(toastCenter.message == nil)
    }

    @Test func failedServiceSaveReportsSave() {
        let repository = FakeSlotRepository(slots: [booked])
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            slotRepository: repository,
            toastCenter: toastCenter
        )

        viewModel.toggleService("s2")
        viewModel.saveService()

        #expect(repository.slots.first?.serviceId == "s1")
        #expect(toastCenter.showsSaveFailure)
    }

    @Test func cancelRestoresTheServiceButKeepsANewOne() {
        let viewModel = makeViewModel(slot: booked, slotRepository: FakeSlotRepository(slots: [booked]))

        viewModel.startChangingService()
        viewModel.select(newService: Service(id: "s4", name: "Брови", price: 300))
        viewModel.stopChangingService()

        #expect(viewModel.hasServiceChanged == false)
        #expect(viewModel.services.contains { $0.id == "s4" })
        #expect(isActions(viewModel.mode))
    }

    @Test func commitWritesTheWholeOrder() {
        let serviceRepository = FakeServiceRepository(services: services)
        let viewModel = makeViewModel(
            slot: booked,
            slotRepository: FakeSlotRepository(slots: [booked]),
            serviceRepository: serviceRepository
        )

        viewModel.moveService("s2", to: "s1")
        viewModel.commitServiceOrder()

        #expect(position(of: "s2", in: serviceRepository) == 0)
        #expect(position(of: "s1", in: serviceRepository) == 1)
        #expect(position(of: "s3", in: serviceRepository) == 2)
    }

    @Test func failedOrderReportsSave() {
        let serviceRepository = FakeServiceRepository(services: services)
        serviceRepository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            slotRepository: FakeSlotRepository(slots: [booked]),
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )

        viewModel.moveService("s2", to: "s1")
        viewModel.commitServiceOrder()

        #expect(position(of: "s2", in: serviceRepository) == 1)
        #expect(toastCenter.showsSaveFailure)
    }

    @Test func rescheduleMovesTheBooking() throws {
        let free = slot("2026-12-12", "11:00")
        let repository = FakeSlotRepository(slots: [booked, free])
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: repository
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)

        #expect(viewModel.canReschedule)
        #expect(viewModel.reschedule() == "2026-12-12")

        let old = try #require(repository.slots.first { $0.id == booked.id })
        let moved = try #require(repository.slots.first { $0.id == "2026-12-12_1100" })

        #expect(old.guest == nil)
        #expect(moved.clientId == "a")
        #expect(moved.serviceId == "s1")
        #expect(isNotifying(viewModel.mode))
    }

    @Test func rescheduleOntoAnOnlineBookingKeepsTheOldOne() {
        let free = slot("2026-12-12", "11:00")
        let taken = slot("2026-12-12", "11:00", client: "b")
        let repository = FakeSlotRepository(slots: [booked, online(taken)])
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: repository
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)
        _ = viewModel.reschedule()

        #expect(repository.slots.map(\.clientId) == ["a", "b"])
    }

    @Test func rescheduledNoteSkipsTheMessage() {
        let noted = slot("2026-12-11", "10:00", note: "мама")
        let free = slot("2026-12-12", "11:00")
        let viewModel = makeViewModel(
            slot: noted,
            slots: [noted, free],
            slotRepository: FakeSlotRepository(slots: [noted, free])
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)

        #expect(viewModel.reschedule() == "2026-12-12")
        #expect(isNotifying(viewModel.mode) == false)
    }

    @Test func failedRescheduleReportsSave() {
        let free = slot("2026-12-12", "11:00")
        let repository = FakeSlotRepository(slots: [booked, free])
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: repository,
            toastCenter: toastCenter
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)

        #expect(viewModel.reschedule() == nil)
        #expect(repository.slots.first { $0.id == booked.id }?.clientId == "a")
        #expect(toastCenter.showsSaveFailure)
    }

    @Test(arguments: [(12, 11, false), (10, 9, false), (10, 13, true)])
    func bookedOrPastTimeIsNoTarget(day: Int, hour: Int, canReschedule: Bool) {
        let taken = slot("2026-12-12", "11:00", client: "b")
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, taken],
            slotRepository: FakeSlotRepository(slots: [booked, taken])
        )

        viewModel.startRescheduling()
        viewModel.rescheduleDay = TestDate.make(2026, 12, day)
        viewModel.addCustomRescheduleTime(ClockTime(minutesOfDay: hour * 60))

        #expect(viewModel.canReschedule == canReschedule)
    }

    @Test func changingTheDayDropsTheTime() {
        let free = slot("2026-12-12", "11:00")
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: FakeSlotRepository(slots: [booked, free])
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)
        viewModel.rescheduleDay = TestDate.make(2026, 12, 13)

        #expect(viewModel.canReschedule == false)
        #expect(viewModel.reschedule() == nil)
    }

    @Test func overlapBlocksAndOffersReplace() {
        let free = slot("2026-12-12", "11:00")
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            plans: [plan("10:30", "12:00")],
            slotRepository: FakeSlotRepository(slots: [booked, free])
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)

        #expect(viewModel.canReschedule == false)
        #expect(viewModel.conflictNotice?.blocksConfirm == true)
        #expect(viewModel.replacement != nil)
        #expect(viewModel.rescheduleReplacing() == "2026-12-12")
    }

    @Test func nearPlanWarnsWithoutReplace() {
        let free = slot("2026-12-12", "11:00")
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            plans: [plan("12:00", "13:00")],
            slotRepository: FakeSlotRepository(slots: [booked, free])
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)

        #expect(viewModel.canReschedule)
        #expect(viewModel.conflictNotice?.level == .near)
        #expect(viewModel.rescheduleReplacing() == nil)
    }

    @Test func startReschedulingForgetsTheLastPick() {
        let free = slot("2026-12-12", "11:00")
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: FakeSlotRepository(slots: [booked, free])
        )

        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)
        viewModel.stopRescheduling()
        viewModel.startRescheduling()

        #expect(viewModel.canReschedule == false)
    }

    @Test func cancelBookingClearsTheGuest() throws {
        let repository = FakeSlotRepository(slots: [booked])
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            slotRepository: repository,
            toastCenter: toastCenter
        )

        viewModel.cancelBooking()

        let stored = try #require(repository.slots.first)

        #expect(stored.clientId == nil)
        #expect(stored.serviceId == nil)
        #expect(toastCenter.message == nil)
    }

    @Test func cancelOffersTheMessage() {
        let viewModel = makeViewModel(
            slot: booked,
            instagram: "anya",
            slotRepository: FakeSlotRepository(slots: [booked])
        )

        viewModel.cancelBooking()

        guard case .notifyClient(let message, let hint) = viewModel.mode else {
            Issue.record("expected the message step")
            return
        }

        #expect(message == BookingMessage.cancelled(date: "2026-12-11", time: "10:00"))
        #expect(hint == String(localized: "schedule.cancel.hint"))
    }

    @Test func changingHerOwnOfflineBookingKeepsAnOnlineOne() {
        let free = slot("2026-12-12", "11:00")
        let repository = FakeSlotRepository(slots: [online(slot("2026-12-11", "10:00", client: "b")), free])
        let viewModel = makeViewModel(
            slot: booked,
            slots: [booked, free],
            slotRepository: repository
        )

        viewModel.toggleService("s2")
        viewModel.saveService()
        pick(TestDate.make(2026, 12, 12), "11:00", in: viewModel)
        _ = viewModel.reschedule()
        viewModel.cancelBooking()

        #expect(repository.slots.map(\.clientId) == ["b", nil])
        #expect(repository.slots.first?.serviceId == "s1")
    }

    @Test func cancelOfAnOnlineBookingFreesTheWindow() {
        let repository = FakeSlotRepository(slots: [online(booked)])
        let viewModel = makeViewModel(slot: online(booked), slotRepository: repository)

        viewModel.cancelBooking()

        #expect(repository.slots.map(\.isBooked) == [false])
    }

    @Test func cancelWithoutContactsJustCloses() {
        let viewModel = makeViewModel(slot: booked, slotRepository: FakeSlotRepository(slots: [booked]))

        viewModel.cancelBooking()

        #expect(isActions(viewModel.mode))
    }

    @Test func failedCancelReportsSave() {
        let repository = FakeSlotRepository(slots: [booked])
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(
            slot: booked,
            instagram: "anya",
            slotRepository: repository,
            toastCenter: toastCenter
        )

        viewModel.cancelBooking()

        #expect(repository.slots.first?.clientId == "a")
        #expect(toastCenter.showsSaveFailure)
        #expect(isActions(viewModel.mode))
    }

    private var booked: Slot {
        slot("2026-12-11", "10:00", client: "a")
    }

    private var services: [Service] {
        [
            Service(id: "s1", name: "Манікюр", price: 500, isActive: true, position: 0),
            Service(id: "s2", name: "Педикюр", price: 700, isActive: true, position: 1),
            Service(id: "s3", name: "Масаж", price: 900, isActive: false, position: 2)
        ]
    }

    private func makeViewModel(
        slot: Slot,
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        instagram: String? = nil,
        slotRepository: FakeSlotRepository,
        serviceRepository: FakeServiceRepository = FakeServiceRepository(),
        toastCenter: ToastCenter? = nil
    ) -> BookingActionsViewModel {
        BookingActionsViewModel(
            slot: slot,
            guestName: "Аня",
            client: slot.clientId.map { Client(id: $0, name: "Аня", instagram: instagram, createdAt: now) },
            services: services,
            slots: slots,
            plans: plans,
            now: now,
            slotRepository: slotRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter ?? ToastCenter()
        )
    }

    private func pick(
        _ day: Date,
        _ time: String,
        in viewModel: BookingActionsViewModel
    ) {
        viewModel.startRescheduling()
        viewModel.rescheduleDay = day
        viewModel.toggleRescheduleTime(time)
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String? = nil,
        note: String? = nil
    ) -> Slot {
        let isBooked = client != nil || note != nil

        return Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time,
            clientId: client,
            note: note,
            serviceId: isBooked ? "s1" : nil,
            serviceName: isBooked ? "Манікюр" : nil,
            servicePrice: isBooked ? 500 : nil
        )
    }

    private func online(_ slot: Slot) -> Slot {
        var slot = slot
        slot.bookedOnline = true

        return slot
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

    private func position(of id: String, in repository: FakeServiceRepository) -> Int? {
        repository.services.first { $0.id == id }?.position
    }

    private func isActions(_ mode: BookingActionsMode) -> Bool {
        if case .actions = mode { true } else { false }
    }

    private func isNotifying(_ mode: BookingActionsMode) -> Bool {
        if case .notifyClient = mode { true } else { false }
    }
}
