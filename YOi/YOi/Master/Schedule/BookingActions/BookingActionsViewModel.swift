import Foundation
import Observation

enum BookingActionsMode {
    case actions
    case changeService
    case reschedule
    case confirmReplace
    case notifyClient(message: String)
}

@MainActor
@Observable
final class BookingActionsViewModel: Identifiable {
    let id = UUID()

    private(set) var mode = BookingActionsMode.actions
    private var rescheduleChoice: RescheduleChoice
    private var serviceChoice: ServiceChoice

    private let slot: Slot
    private let guestName: String
    private let client: Client?
    private var initialChoice: ServiceChoice
    private let initialReschedule: RescheduleChoice
    private let plans: [PlanEvent]
    private let now: Date
    private let slotRepository: SlotRepository
    private let serviceRepository: ServiceRepository
    private let toastCenter: ToastCenter

    init(
        slot: Slot,
        guestName: String,
        client: Client?,
        services: [Service],
        slots: [Slot],
        plans: [PlanEvent],
        now: Date,
        slotRepository: SlotRepository,
        serviceRepository: ServiceRepository,
        toastCenter: ToastCenter
    ) {
        self.slot = slot
        self.guestName = guestName
        self.plans = plans
        self.now = now
        self.client = client
        self.slotRepository = slotRepository
        self.serviceRepository = serviceRepository
        self.toastCenter = toastCenter
        let choice = ServiceChoice(services: services, pinning: slot)
        initialChoice = choice
        serviceChoice = choice
        initialReschedule = RescheduleChoice(booking: slot, slots: slots, now: now)
        rescheduleChoice = initialReschedule
    }

    var title: String {
        switch mode {
        case .reschedule, .confirmReplace: String(localized: "schedule.reschedule.title")
        case .actions, .changeService, .notifyClient: guestName
        }
    }

    var subtitle: String {
        switch mode {
        case .reschedule, .confirmReplace:
            return "\(guestName) · \(SlotWhen.text(for: slot))"
        case .notifyClient:
            return String(localized: "schedule.reschedule.copied")
        case .actions, .changeService:
            let service = slot.serviceName ?? String(localized: "service.none")

            return "\(SlotWhen.text(for: slot)) · \(service)"
        }
    }

    var contacts: [ClientContact] {
        client?.contacts ?? []
    }

    var cardClientId: String? {
        client?.id
    }

    var services: [ChoiceChip] {
        serviceChoice.chips
    }

    var hasServiceChanged: Bool {
        serviceChoice.selectedId != slot.serviceId
    }

    func startChangingService() {
        mode = .changeService
    }

    func stopChangingService() {
        serviceChoice = initialChoice
        mode = .actions
    }

    func toggleService(_ id: String) {
        serviceChoice.toggle(id)
    }

    func moveService(_ id: String, to targetId: String) {
        serviceChoice.move(id, to: targetId)
        initialChoice.move(id, to: targetId)
    }

    func commitServiceOrder() {
        do {
            try serviceRepository.reorder(ids: serviceChoice.orderedIds)
        } catch {
            toastCenter.reportSaveFailure()
        }
    }

    func makeNewServiceForm() -> ServiceFormViewModel {
        ServiceFormViewModel(mode: .add(position: serviceChoice.nextPosition), serviceRepository: serviceRepository)
    }

    func select(newService: Service) {
        initialChoice.add(newService)
        serviceChoice.select(newService: newService)
    }

    func saveService() {
        guard hasServiceChanged, let slotId = slot.id, let guest = slot.guest else { return }

        let booking = SlotBooking(guest: guest, service: serviceChoice.selectedService)

        do {
            try slotRepository.rebook(slotId: slotId, booking)
        } catch {
            toastCenter.reportSaveFailure()
        }
    }

    var rescheduleDay: Date {
        get { rescheduleChoice.day }
        set { rescheduleChoice.day = newValue }
    }

    var rescheduleDays: [Date] {
        rescheduleChoice.days
    }

    var rescheduleMarkedDays: Set<String> {
        rescheduleChoice.markedDays
    }

    var rescheduleDayText: String {
        rescheduleChoice.dayText
    }

    var rescheduleTimes: [TimeChipItem] {
        rescheduleChoice.times
    }

    var conflictNotice: ConflictNotice? {
        ConflictNotice(conflicts, subject: .window)
    }

    var replacement: WindowReplacement? {
        WindowReplacement(conflicts)
    }

    var isConfirmingReplace: Bool {
        if case .confirmReplace = mode { true } else { false }
    }

    var canReschedule: Bool {
        rescheduleChoice.target != nil && conflictNotice?.blocksConfirm != true
    }

    func toggleRescheduleTime(_ time: String) {
        rescheduleChoice.toggle(time)
    }

    func addCustomRescheduleTime(_ time: ClockTime) {
        rescheduleChoice.setCustom(time)
    }

    func removeCustomRescheduleTime(_ time: String) {
        rescheduleChoice.removeCustom(time)
    }

    func startRescheduling() {
        rescheduleChoice = initialReschedule
        mode = .reschedule
    }

    func stopRescheduling() {
        mode = .actions
    }

    func startConfirmingReplace() {
        mode = .confirmReplace
    }

    func stopConfirmingReplace() {
        mode = .reschedule
    }

    func rescheduleReplacing() -> String? {
        guard replacement != nil else { return nil }

        return reschedule()
    }

    func reschedule() -> String? {
        guard
            let target = rescheduleChoice.target,
            let slotId = slot.id,
            let booking = SlotBooking(bookedSlot: slot)
        else { return nil }

        do {
            try slotRepository.reschedule(
                slotId: slotId,
                booking,
                toDate: target.date,
                time: target.time
            )
        } catch {
            toastCenter.reportSaveFailure()
            return nil
        }

        if slot.guest?.clientId != nil {
            mode = .notifyClient(message: BookingMessage.rescheduled(date: target.date, time: target.time))
        }

        return target.date
    }

    private var conflicts: [WindowConflict] {
        guard let target = rescheduleChoice.target else { return [] }

        return WindowConflict.find(
            windows: [Slot(date: target.date, time: target.time)],
            plans: plans,
            now: now
        )
    }

    func cancelBooking() {
        guard let slotId = slot.id else { return }

        do {
            try slotRepository.clearBooking(slotId: slotId)
        } catch {
            toastCenter.reportSaveFailure()
            return
        }

        if let notice = CancelNotice(
            slot: slot,
            guestName: guestName,
            client: client,
            now: now
        ) {
            mode = .notifyClient(message: notice.message)
        }
    }
}
