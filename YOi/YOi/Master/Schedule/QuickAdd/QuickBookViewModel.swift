import Foundation
import Observation

@MainActor
@Observable
final class QuickBookViewModel: Identifiable {
    let id = UUID()
    let choice: ClientBookingChoice
    var time = WorkHours.defaultCustomTime
    private(set) var isConfirmingReplace = false
    private(set) var regularBooking: RegularBookingViewModel?

    private let day: Date
    private let dayId: String
    private let bookedIds: Set<String>
    private let plans: [PlanEvent]
    private let now: Date
    private let slotRepository: SlotRepository

    init(
        day: Date,
        slots: [Slot],
        plans: [PlanEvent],
        clients: [Client],
        services: [Service],
        now: Date,
        slotRepository: SlotRepository,
        clientRepository: ClientRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter
    ) {
        self.day = day
        dayId = DateFormat.date.string(from: day)
        bookedIds = Set(
            slots
                .filter(\.isBooked)
                .map { Slot.documentId(date: $0.date, time: $0.time) }
        )
        self.plans = plans
        self.now = now
        self.slotRepository = slotRepository
        choice = ClientBookingChoice(
            clients: clients,
            services: services,
            clientRepository: clientRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )
    }

    var subtitle: String {
        DateFormat.weekdayDayMonth.string(from: day)
    }

    var notice: ConflictNotice? {
        if bookedIds.contains(candidateId) {
            let text = String(localized: "schedule.quickAdd.taken \(DateFormat.displayTime(candidate.time))")

            return .overlap(ConflictEntry(id: "taken", text: text))
        }

        return ConflictNotice(conflicts, subject: .window)
    }

    var canBook: Bool {
        choice.hasGuest && notice?.blocksConfirm != true
    }

    var replacement: WindowReplacement? {
        guard bookedIds.contains(candidateId) == false else { return nil }

        return WindowReplacement(conflicts)
    }

    var canReplace: Bool {
        choice.hasGuest
    }

    func startRegularBooking(now: Date = .now) {
        guard let guestName = choice.guestName else { return }

        regularBooking = RegularBookingViewModel(
            day: day,
            time: DateFormat.storageTime(minutesOfDay: time.minutesOfDay),
            guestName: guestName,
            serviceName: choice.selectedService?.name,
            now: now
        )
    }

    func stopRegularBooking() {
        regularBooking = nil
    }

    func startConfirmingReplace() {
        isConfirmingReplace = true
    }

    func stopConfirmingReplace() {
        isConfirmingReplace = false
    }

    func book() -> AddedNotice? {
        guard canBook, let guest = choice.guest else { return nil }

        return save(guest: guest)
    }

    func bookReplacing() -> AddedNotice? {
        guard replacement != nil, let guest = choice.guest else { return nil }

        return save(guest: guest)
    }

    private func save(guest: SlotGuest) -> AddedNotice {
        let slot = candidate
        let booking = SlotBooking(guest: guest, service: choice.selectedService)

        do {
            try slotRepository.addBooked(
                date: slot.date,
                time: slot.time,
                booking
            )
            return AddedNotice(kind: .booking, outcome: .saved(dates: [slot.date]))
        } catch {
            return AddedNotice(kind: .booking, outcome: .failed)
        }
    }

    private var conflicts: [WindowConflict] {
        WindowConflict.find(
            windows: [candidate],
            plans: plans,
            now: now
        )
    }

    private var candidate: Slot {
        Slot(date: dayId, time: DateFormat.storageTime(minutesOfDay: time.minutesOfDay))
    }

    private var candidateId: String {
        Slot.documentId(date: candidate.date, time: candidate.time)
    }
}
