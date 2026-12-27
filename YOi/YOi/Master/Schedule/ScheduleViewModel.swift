import Foundation
import Observation

@MainActor
@Observable
final class ScheduleViewModel {
    private enum Listener {
        case slots, plans, templates, clients, services, messageTemplate
    }

    var selectedDate = Date.now
    var mode = ScheduleMode.week
    var destination: ScheduleDestination?

    private(set) var hasLoaded = false
    private var requestedBooking: BookingNotification?
    private var isRequestConfirmed = false
    private var loadedListeners: Set<Listener> = []
    private var failedListeners: Set<Listener> = []
    private var slots: [Slot] = []
    private var directory = ClientDirectory(clients: [], isLoaded: false)
    private var services: [Service] = []
    private var templates: [EventTemplate] = []
    private var plans: [PlanEvent] = []
    private var messageTemplate = MessageTemplate()
    private var monthPager = MonthPager(showing: .now, earliest: Slot.historyStartDate(now: .now))

    private let slotRepository: SlotRepository
    private let clientRepository: ClientRepository
    private let serviceRepository: ServiceRepository
    private let templateRepository: EventTemplateRepository
    private let eventRepository: EventRepository
    private let messageTemplateRepository: MessageTemplateRepository
    private let toastCenter: ToastCenter
    private let eventFeeds: [ExternalEventFeed]

    var unavailableSources: [CalendarSource] {
        eventFeeds.flatMap(\.unavailableSources)
    }

    var monthTitle: String {
        DateFormat.monthYear.string(from: selectedDate).capitalized
    }

    var shownMonthTitle: String {
        DateFormat.monthYear.string(from: monthPager.grid.start).capitalized
    }

    var canShowPreviousMonth: Bool {
        monthPager.canGoBack
    }

    var hasFailed: Bool {
        failedListeners.isEmpty == false
    }

    var areSlotsReady: Bool {
        hasLoaded && hasFailed == false
    }

    var isRequestedBookingReady: Bool {
        guard
            let requested = requestedBooking,
            hasFailed == false,
            loadedListeners.isSuperset(of: [.slots, .clients, .plans, .services]),
            Self.holds(requested, in: slots)
        else { return false }

        return isRequestConfirmed || directory.client(for: requested.clientId) != nil
    }

    var requestedBookingId: String? {
        requestedBooking?.id
    }

    private var selectedDayId: String {
        DateFormat.date.string(from: selectedDate)
    }

    init(
        toastCenter: ToastCenter,
        slotRepository: SlotRepository = FirestoreSlotRepository(),
        clientRepository: ClientRepository = FirestoreClientRepository(),
        serviceRepository: ServiceRepository = FirestoreServiceRepository(),
        templateRepository: EventTemplateRepository = FirestoreEventTemplateRepository(),
        eventRepository: EventRepository = FirestoreEventRepository(),
        messageTemplateRepository: MessageTemplateRepository = FirestoreMessageTemplateRepository(),
        eventFeeds: [ExternalEventFeed] = []
    ) {
        self.eventFeeds = eventFeeds
        self.slotRepository = slotRepository
        self.clientRepository = clientRepository
        self.serviceRepository = serviceRepository
        self.templateRepository = templateRepository
        self.eventRepository = eventRepository
        self.messageTemplateRepository = messageTemplateRepository
        self.toastCenter = toastCenter
    }

    func showMonthOfSelectedDate() {
        monthPager = MonthPager(showing: selectedDate, earliest: Slot.historyStartDate(now: .now))
    }

    func showPreviousMonth() {
        monthPager.showPrevious()
    }

    func showNextMonth() {
        monthPager.showNext()
    }

    func monthScrollTarget(now: Date) -> String {
        let month = monthPager.grid

        guard month == MonthGrid(containing: now) else {
            return DateFormat.date.string(from: month.start)
        }

        let calendar = DateFormat.calendar
        let today = calendar.component(.day, from: now)
        let target = calendar.date(
            byAdding: .day,
            value: max(today - 2, 0),
            to: month.start
        ) ?? month.start

        return DateFormat.date.string(from: target)
    }

    func monthTable(now: Date, currency: Currency) -> MonthTable {
        MonthTable.make(
            month: monthPager.grid,
            slots: slots,
            plans: plans,
            events: externalEvents,
            guestName: directory.name(for:),
            now: now,
            currency: currency
        )
    }

    func items(now: Date, currency: Currency) -> [ScheduleItem] {
        guard hasFailed == false else { return [] }

        return ScheduleDayItems.make(
            day: selectedDayId,
            slots: slots,
            plans: plans,
            events: externalEvents,
            guestName: directory.name(for:),
            now: now,
            currency: currency
        )
    }

    func addPlans(_ newPlans: [PlanEvent]) -> AddedNotice? {
        guard newPlans.isEmpty == false else { return nil }

        do {
            try eventRepository.add(newPlans)
            return AddedNotice(kind: .plans, outcome: .saved(dates: newPlans.map(\.date)))
        } catch {
            return AddedNotice(kind: .plans, outcome: .failed)
        }
    }

    func replaceWindows(_ windows: [ShownWindow], with newPlans: [PlanEvent]) -> AddedNotice? {
        let notice = addPlans(newPlans)

        guard let notice, notice.isSaved else { return notice }

        return saved(notice, orElse: .windowsKept) { try deleteWindows(windows) }
    }

    func applyingCuts(_ replacement: WindowReplacement, to notice: AddedNotice?) -> AddedNotice? {
        guard let notice, notice.isSaved else { return notice }

        return saved(notice, orElse: .plansUncut) { try cut(replacement) }
    }

    func cutPlans(_ replacement: WindowReplacement) {
        reportingFailure { try cut(replacement) }
    }

    func updatePlan(_ plan: PlanEvent) {
        reportingFailure { try eventRepository.update(plan) }
    }

    func replaceWindows(_ windows: [ShownWindow], moving plan: PlanEvent) {
        reportingFailure {
            try eventRepository.update(plan)
            try deleteWindows(windows)
        }
    }

    func deletePlan(id: String) {
        reportingFailure { try eventRepository.delete(id: id) }
    }

    private func cut(_ replacement: WindowReplacement) throws {
        for plan in replacement.trimmedPlans {
            try eventRepository.update(plan)
        }

        for id in replacement.deletedPlanIds {
            try eventRepository.delete(id: id)
        }
    }

    private func saved(
        _ notice: AddedNotice,
        orElse failure: AddedNotice.Outcome,
        after write: () throws -> Void
    ) -> AddedNotice {
        do {
            try write()
            return notice
        } catch {
            return AddedNotice(kind: notice.kind, outcome: failure)
        }
    }

    private func reportingFailure(of write: () throws -> Void) {
        do {
            try write()
        } catch {
            toastCenter.reportSaveFailure()
        }
    }

    func observeSlots() async {
        do {
            for try await updatedSlots in slotRepository.observeSlots() {
                slots = updatedSlots
                failedListeners.remove(.slots)
                loadedListeners.insert(.slots)
                hasLoaded = true
            }
        } catch {
            slots = []
            failedListeners.insert(.slots)
            hasLoaded = true
        }
    }

    func observePlans() async {
        do {
            for try await updatedPlans in eventRepository.observeEvents() {
                plans = updatedPlans
                failedListeners.remove(.plans)
                loadedListeners.insert(.plans)
            }
        } catch {
            plans = []
            failedListeners.insert(.plans)
        }
    }

    func observeTemplates() async {
        do {
            for try await updatedTemplates in templateRepository.observeTemplates() {
                templates = updatedTemplates
                failedListeners.remove(.templates)
                loadedListeners.insert(.templates)
            }
        } catch {
            templates = []
            failedListeners.insert(.templates)
        }
    }

    func observeClients() async {
        do {
            for try await clients in clientRepository.observeClients() {
                directory = ClientDirectory(clients: clients, isLoaded: true)
                failedListeners.remove(.clients)
                loadedListeners.insert(.clients)
            }
        } catch {
            directory = ClientDirectory(clients: [], isLoaded: false)
            failedListeners.insert(.clients)
        }
    }

    func observeMessageTemplate() async {
        do {
            for try await template in messageTemplateRepository.observe() {
                messageTemplate = template
                failedListeners.remove(.messageTemplate)
                loadedListeners.insert(.messageTemplate)
            }
        } catch {
            messageTemplate = MessageTemplate()
            failedListeners.insert(.messageTemplate)
        }
    }

    func observeServices() async {
        do {
            for try await updatedServices in serviceRepository.observeServices() {
                services = updatedServices
                failedListeners.remove(.services)
                loadedListeners.insert(.services)
            }
        } catch {
            services = []
            failedListeners.insert(.services)
        }
    }

    func select(dayId: String) {
        guard let date = DateFormat.date.date(from: dayId) else { return }

        selectedDate = date
    }

    func openDay(_ dayId: String, keepsPushedScreen: Bool = false) {
        select(dayId: dayId)
        mode = .week

        if keepsPushedScreen == false {
            destination = nil
        }
    }

    func openBooking(_ notification: BookingNotification) {
        openDay(notification.date)
        requestedBooking = notification
        isRequestConfirmed = false
    }

    func confirmRequestedBooking() async {
        guard let requested = requestedBooking, isRequestedBookingReady == false else { return }

        guard
            let stored = try? await slotRepository.fetchSlots(
                from: requested.date,
                to: DateFormat.dayId(after: requested.date)
            ),
            requested == requestedBooking
        else { return }

        guard Self.holds(requested, in: stored) == false else {
            isRequestConfirmed = true
            return
        }

        requestedBooking = nil

        if isShowing(requested) {
            toastCenter.show(.bookingGone)
        }
    }

    func takeRequestedBooking(now: Date = .now) -> BookingActionsViewModel? {
        guard let requested = requestedBooking, isRequestedBookingReady else { return nil }

        requestedBooking = nil

        guard isShowing(requested) else { return nil }

        return makeBookingActionsViewModel(slotId: requested.slotId, now: now)
    }

    private func isShowing(_ requested: BookingNotification) -> Bool {
        requested.date == selectedDayId && destination == nil
    }

    private static func holds(_ requested: BookingNotification, in slots: [Slot]) -> Bool {
        slots.contains { $0.id == requested.slotId && $0.clientId == requested.clientId }
    }

    func firstFreeSlotId(in items: [ScheduleItem]) -> String? {
        for case .slot(let slot) in items where slot.booking == nil && slot.isPast == false {
            return slot.id
        }

        return nil
    }

    func showNearestFreeWindow(now: Date = .now) {
        let nearest = slots
            .filter { $0.isBooked == false && $0.isPast(now: now) == false }
            .min { ($0.date, $0.time) < ($1.date, $1.time) }

        guard let nearest else { return }

        select(dayId: nearest.date)
    }

    func completedOnboardingSteps(now: Date) -> Set<OnboardingStep> {
        let upcoming = slots.filter { $0.isPast(now: now) == false }
        var steps: Set<OnboardingStep> = []

        if services.isEmpty == false {
            steps.insert(.services)
        }

        if directory.clients.isEmpty == false {
            steps.insert(.client)
        }

        if upcoming.isEmpty == false {
            steps.insert(.windows)
        }

        if upcoming.contains(where: \.isBooked) {
            steps.insert(.booking)
        }

        return steps
    }

    @discardableResult
    func delete(_ window: ShownWindow, now: Date = .now) -> CancelNotice? {
        let notice = cancelNotice(for: window, now: now)

        do {
            try slotRepository.delete(window)
            return notice
        } catch {
            toastCenter.reportSaveFailure()
            return nil
        }
    }

    private func cancelNotice(for window: ShownWindow, now: Date) -> CancelNotice? {
        guard
            let guest = window.guest,
            let slot = slots.first(where: { $0.id == window.id }),
            slot.guest == guest
        else { return nil }

        return CancelNotice(
            slot: slot,
            guestName: directory.name(for: guest),
            client: slot.clientId.flatMap(directory.client(for:)),
            now: now
        )
    }

    private func deleteWindows(_ windows: [ShownWindow]) throws {
        for window in windows {
            try slotRepository.delete(window)
        }
    }

    private var externalEvents: [ExternalEvent] {
        eventFeeds.flatMap(\.events)
    }

    private var eventDays: Set<String> {
        Set(externalEvents.map(\.date))
    }

    func makeFillMonthViewModel(now: Date = .now) -> FillMonthViewModel {
        FillMonthViewModel(
            month: selectedDate,
            existing: slots,
            plans: plans,
            eventDays: eventDays,
            now: now,
            slotRepository: slotRepository
        )
    }

    func makeAddPlanViewModel(currency: Currency, now: Date = .now) -> AddPlanViewModel {
        AddPlanViewModel(
            month: selectedDate,
            templates: templates,
            plannedDays: Set(plans.map(\.date)),
            eventDays: eventDays,
            slots: slots,
            now: now,
            directory: directory,
            currency: currency
        )
    }

    func canQuickAdd(now: Date) -> Bool {
        areSlotsReady && selectedDayId >= DateFormat.date.string(from: Slot.liveMonthsStartDate(now: now))
    }

    func makeQuickBookViewModel(now: Date = .now) -> QuickBookViewModel {
        QuickBookViewModel(
            day: selectedDate,
            context: bookingContext,
            services: services,
            now: now,
            slotRepository: slotRepository,
            clientRepository: clientRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )
    }

    func makeQuickAddPlanViewModel(currency: Currency, now: Date = .now) -> AddPlanViewModel? {
        guard selectedDayId >= DateFormat.date.string(from: now) else { return nil }

        return AddPlanViewModel(
            day: selectedDate,
            templates: templates,
            plannedDays: Set(plans.map(\.date)),
            eventDays: eventDays,
            slots: slots,
            now: now,
            directory: directory,
            currency: currency
        )
    }

    func makeBookClientViewModel(slotId: String) -> BookClientViewModel? {
        guard let slot = slots.first(where: { $0.id == slotId }), slot.isBooked == false else { return nil }

        return BookClientViewModel(
            slot: slot,
            context: bookingContext,
            services: services,
            slotRepository: slotRepository,
            clientRepository: clientRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )
    }

    private var bookingContext: BookingContext {
        BookingContext(
            slots: slots,
            plans: plans,
            directory: directory
        )
    }

    func makeBookingActionsViewModel(slotId: String, now: Date = .now) -> BookingActionsViewModel? {
        guard
            directory.isLoaded,
            let slot = slots.first(where: { $0.id == slotId }),
            let guest = slot.guest
        else { return nil }

        return BookingActionsViewModel(
            slot: slot,
            guestName: directory.name(for: guest),
            client: slot.clientId.flatMap(directory.client(for:)),
            services: services,
            slots: slots,
            plans: plans,
            now: now,
            slotRepository: slotRepository,
            serviceRepository: serviceRepository,
            toastCenter: toastCenter
        )
    }

    func makePlanActionsViewModel(
        planId: String,
        currency: Currency,
        now: Date = .now
    ) -> PlanActionsViewModel? {
        guard let plan = plans.first(where: { $0.id == planId }) else { return nil }

        return PlanActionsViewModel(
            plan: plan,
            templates: templates,
            plannedDays: Set(plans.map(\.date)),
            slots: slots,
            now: now,
            directory: directory,
            currency: currency
        )
    }

    func makeClientCardViewModel(clientId: String) -> ClientCardViewModel {
        ClientCardViewModel(
            clientId: clientId,
            takenHandles: directory.clients.takenHandles,
            clientRepository: clientRepository,
            slotRepository: slotRepository
        )
    }

    func makeSendScheduleViewModel(now: Date = .now) -> SendScheduleViewModel {
        SendScheduleViewModel(
            slots: slots,
            clients: directory.clients,
            now: now,
            toastCenter: toastCenter,
            template: messageTemplate,
            repository: messageTemplateRepository
        )
    }

    func makeJumpToDateViewModel(now: Date = .now) -> JumpToDateViewModel {
        JumpToDateViewModel(
            selectedDate: selectedDate,
            datesWithSlots: Set(slots.map(\.date)),
            eventDays: eventDays,
            now: now
        )
    }
}

private extension ToastMessage {
    static var bookingGone: ToastMessage {
        ToastMessage(text: String(localized: "notifications.bookingGone"), style: .failure)
    }
}
