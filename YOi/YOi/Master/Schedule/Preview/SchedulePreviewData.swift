import Foundation

#if DEBUG
enum SchedulePreviewData {
    static let slots: [Slot] = [
        Slot(id: "slot-0900", date: today, time: "09:00"),
        Slot(id: "slot-1100", date: today, time: "11:00", clientId: "client-olya", serviceId: "svc-classic", serviceName: "Класичний манікюр", servicePrice: 500),
        Slot(id: "slot-1300", date: today, time: "13:00", clientId: "client-kate"),
        Slot(id: "slot-1500", date: today, time: "15:00", note: "Аня манік"),
        Slot(id: "slot-1600", date: today, time: "16:00")
    ]

    static let templates: [EventTemplate] = [
        EventTemplate(id: "tpl-boxing", emoji: "🥊", name: "Бокс"),
        EventTemplate(id: "tpl-run", emoji: "🏃‍♀️", name: "Біг"),
        EventTemplate(id: "tpl-dentist", emoji: "🦷", name: "Стоматолог"),
        EventTemplate(id: "tpl-yoga", emoji: "🧘‍♀️", name: "Йога")
    ]

    static let plans: [PlanEvent] = [
        PlanEvent(date: today, startTime: "07:30", endTime: "08:30", templateId: "tpl-run", emoji: "🏃‍♀️", name: "Біг"),
        PlanEvent(date: today, startTime: "13:00", endTime: "14:30", templateId: "tpl-boxing", emoji: "🥊", name: "Бокс")
    ]

    static var planItems: [PlanItem] {
        plans.enumerated().map { index, plan in
            var stored = plan
            stored.id = "plan-\(index)"

            return PlanItem(plan: stored, now: noon)
        }
    }

    static let dayStates: [MonthDay] = [
        MonthDay(id: "past", numberText: "12", isEnabled: false, isToday: false, isSelected: false, hasSlots: true, hasEvents: false, conflict: nil),
        MonthDay(id: "today", numberText: "17", isEnabled: true, isToday: true, isSelected: false, hasSlots: false, hasEvents: true, conflict: nil),
        MonthDay(id: "slots", numberText: "19", isEnabled: true, isToday: false, isSelected: false, hasSlots: true, hasEvents: false, conflict: nil),
        MonthDay(id: "slotsAndEvents", numberText: "21", isEnabled: true, isToday: false, isSelected: false, hasSlots: true, hasEvents: true, conflict: nil),
        MonthDay(id: "selected", numberText: "20", isEnabled: true, isToday: false, isSelected: true, hasSlots: false, hasEvents: false, conflict: nil),
        MonthDay(id: "both", numberText: "26", isEnabled: true, isToday: false, isSelected: true, hasSlots: true, hasEvents: true, conflict: nil),
        MonthDay(id: "overlap", numberText: "27", isEnabled: true, isToday: false, isSelected: true, hasSlots: true, hasEvents: true, conflict: .overlap),
        MonthDay(id: "near", numberText: "28", isEnabled: true, isToday: false, isSelected: true, hasSlots: false, hasEvents: false, conflict: .near)
    ]

    static let overlapNotice = ConflictNotice.overlap(ConflictEntry(id: "overlap", text: "5.10 о 10:00 · 🥊 Бокс"))

    static let replacedWindows: [ConflictEntry] = [
        ConflictEntry(id: "booked-0", text: "10:00 · Олена · Манікюр · 150 zł"),
        ConflictEntry(id: "free-1", text: "12:00 · вільне вікно")
    ]

    static let nearNotice = ConflictNotice.near([ConflictEntry(id: "near", text: "5.10 о 9:00 · 🥊 Бокс о 10:00")])

    static let nearEntries: [ConflictEntry] = [
        ConflictEntry(id: "near-0", text: "5.10 о 9:00 · 🥊 Бокс о 10:00"),
        ConflictEntry(id: "near-1", text: "7.10 о 11:00 · 🦷 Стоматолог-ортодонт о 12:00"),
        ConflictEntry(id: "near-2", text: "12.10 о 9:00 · 🥊 Бокс о 10:00"),
        ConflictEntry(id: "near-3", text: "14.10 о 11:00 · 🦷 Стоматолог-ортодонт о 12:00"),
        ConflictEntry(id: "near-4", text: "19.10 о 9:00 · 🥊 Бокс о 10:00"),
        ConflictEntry(id: "near-5", text: "21.10 о 17:00 · 🏃‍♀️ Біг о 18:00"),
        ConflictEntry(id: "near-6", text: "26.10 о 9:00 · 🥊 Бокс о 10:00"),
        ConflictEntry(id: "near-7", text: "28.10 о 17:00 · 🏃‍♀️ Біг о 18:00"),
        ConflictEntry(id: "near-8", text: "30.10 о 9:30 · 🥊 Бокс о 10:00")
    ]

    static let nearNotices = ConflictNotice.near(nearEntries)

    static var bookingContext: BookingContext {
        BookingContext(
            slots: slots,
            plans: plans,
            directory: ClientDirectory(clients: ClientsPreviewData.clients, isLoaded: true)
        )
    }

    static var items: [SlotItem] {
        let directory = ClientDirectory(clients: ClientsPreviewData.clients, isLoaded: true)

        return slots.map { slot in
            SlotItem(
                slot: slot,
                guestName: slot.guest.map(directory.name(for:)) ?? "",
                conflict: ["slot-0900", "slot-1100"].contains(slot.id) ? .near : nil,
                now: noon,
                currency: .pln
            )
        }
    }

    static let options: [BookClientOption] = [
        BookClientOption(id: "client-olya", title: "Оля", subtitle: "@olya.nails", initial: "О", isSelected: true),
        BookClientOption(id: "client-kate", title: "Катя", subtitle: nil, initial: "К", isSelected: false)
    ]

    static let serviceChips: [ChoiceChip] = [
        ChoiceChip(id: "svc-classic", title: "Класичний манікюр", isSelected: true),
        ChoiceChip(id: "svc-hybrid", title: "Манікюр гібридний (гель-лак) з укріпленням", isSelected: false)
    ]

    @MainActor
    static var bookClient: BookClientViewModel {
        let viewModel = BookClientViewModel(
            slot: slots[0],
            context: bookingContext,
            services: ServicesPreviewData.services,
            slotRepository: FakeSlotRepository(slots: slots),
            clientRepository: FakeClientRepository(clients: ClientsPreviewData.clients),
            serviceRepository: FakeServiceRepository(services: ServicesPreviewData.services),
            toastCenter: ToastCenter()
        )

        viewModel.choice.text = "Оля"
        viewModel.choice.toggleService("svc-classic")

        return viewModel
    }

    @MainActor
    static var bookingActions: BookingActionsViewModel {
        let viewModel = BookingActionsViewModel(
            slot: slots[1],
            guestName: ClientsPreviewData.clients[0].displayName,
            client: ClientsPreviewData.clients.first,
            services: ServicesPreviewData.services,
            slots: slots,
            plans: plans,
            now: .now,
            slotRepository: FakeSlotRepository(slots: slots),
            serviceRepository: FakeServiceRepository(services: ServicesPreviewData.services),
            toastCenter: ToastCenter()
        )

        viewModel.addCustomRescheduleTime(ClockTime(minutesOfDay: 13 * 60 + 30))

        return viewModel
    }

    static var cancelNotice: CancelNotice? {
        CancelNotice(
            slot: slots[1],
            guestName: ClientsPreviewData.clients[0].displayName,
            client: ClientsPreviewData.clients.first,
            now: .distantPast
        )
    }

    @MainActor
    static var fillMonth: FillMonthViewModel {
        let viewModel = FillMonthViewModel(
            month: .now,
            existing: slots,
            plans: dailyPlans("13:00", "14:00"),
            now: .now,
            slotRepository: FakeSlotRepository(slots: slots)
        )

        viewModel.days.toggleWeekday(MonthGrid.column(of: .now))
        viewModel.toggleTime("12:00")
        viewModel.toggleTime("14:00")
        viewModel.addCustomTime(ClockTime(minutesOfDay: 17 * 60 + 30))

        return viewModel
    }

    @MainActor
    static var regularBooking: RegularBookingViewModel {
        let client = ClientsPreviewData.clients[0]
        let viewModel = RegularBookingViewModel(
            day: .now,
            time: "09:00",
            booking: SlotBooking(guest: .client(id: client.id ?? ""), service: ServicesPreviewData.services[0]),
            guestName: client.displayName,
            context: bookingContext,
            now: noon,
            slotRepository: FakeSlotRepository(slots: slots)
        )

        viewModel.days.toggleWeekday(MonthGrid.column(of: .now))
        viewModel.toggleTime("18:00")

        return viewModel
    }

    @MainActor
    static var addPlan: AddPlanViewModel {
        let viewModel = AddPlanViewModel(
            month: .now,
            templates: templates,
            plannedDays: [today],
            slots: dailySlots("11:00"),
            now: .now,
            directory: ClientDirectory(clients: [], isLoaded: false),
            currency: .pln
        )

        viewModel.days.toggleWeekday(MonthGrid.column(of: .now))
        viewModel.selectTemplate("tpl-boxing")
        viewModel.times.start = ClockTime(minutesOfDay: 10 * 60 + 30)
        viewModel.times.end = ClockTime(minutesOfDay: 11 * 60 + 30)
        viewModel.times.editing = .end

        return viewModel
    }

    @MainActor
    static var quickBook: QuickBookViewModel {
        let viewModel = QuickBookViewModel(
            day: .now,
            context: bookingContext,
            services: ServicesPreviewData.services,
            now: noon,
            slotRepository: FakeSlotRepository(slots: slots),
            clientRepository: FakeClientRepository(clients: ClientsPreviewData.clients),
            serviceRepository: FakeServiceRepository(services: ServicesPreviewData.services),
            toastCenter: ToastCenter()
        )

        viewModel.time = ClockTime(minutesOfDay: 11 * 60)
        viewModel.choice.pick("client-olya")

        return viewModel
    }

    @MainActor
    static var quickAddPlan: AddPlanViewModel {
        let viewModel = AddPlanViewModel(
            day: .now,
            templates: templates,
            plannedDays: [today],
            slots: dailySlots("11:00"),
            now: .now,
            directory: ClientDirectory(clients: [], isLoaded: false),
            currency: .pln
        )

        viewModel.selectTemplate("tpl-boxing")

        return viewModel
    }

    @MainActor
    static var planActions: PlanActionsViewModel {
        var plan = plans[1]
        plan.id = "plan-1"

        let viewModel = PlanActionsViewModel(
            plan: plan,
            templates: templates,
            plannedDays: Set(plans.map(\.date)),
            slots: slots,
            now: .now,
            directory: ClientDirectory(clients: [], isLoaded: false),
            currency: .pln
        )

        viewModel.move.times.start = ClockTime(minutesOfDay: 17 * 60)
        viewModel.move.times.end = ClockTime(minutesOfDay: 18 * 60)

        return viewModel
    }

    @MainActor
    static var jumpToDate: JumpToDateViewModel {
        JumpToDateViewModel(
            selectedDate: .now,
            datesWithSlots: [today],
            eventDays: [today],
            now: .now
        )
    }

    static let sendScheduleDays: [(day: Int, times: [String])] = [
        (1, ["09:00", "11:00", "13:00", "16:00"]), (2, ["09:00", "11:00", "13:00"]), (5, ["14:00", "19:00"]),
        (6, ["11:00", "13:00"]), (7, ["12:00", "14:00"]), (8, ["11:30", "13:30", "16:30"]),
        (9, ["09:00", "11:00", "13:00"]), (12, ["12:00", "14:00"]), (13, ["09:00", "11:00", "13:00"]),
        (14, ["12:00", "14:00", "19:00"]), (16, ["09:00", "11:00", "13:00"]), (17, ["11:30"]),
        (19, ["12:00", "14:00", "17:00", "19:00"]), (20, ["09:00", "13:00"]), (21, ["12:00", "14:00"]),
        (22, ["09:00", "11:00", "13:00", "16:00"]), (23, ["11:00", "13:00", "16:00"]), (24, ["09:30"]),
        (26, ["12:00", "14:00", "17:00", "19:00"]), (27, ["11:00", "13:00"]), (28, ["12:00", "14:00"])
    ]

    static var sendScheduleSlots: [Slot] {
        let freeSlots = sendScheduleDays.flatMap { day, times in
            times.map { time in
                Slot(id: "send-\(day)-\(time)", date: dayId(day), time: time)
            }
        }

        return freeSlots + [Slot(id: "send-booked", date: dayId(5), time: "11:00", clientId: "client-olya")]
    }

    @MainActor
    static var sendSchedule: SendScheduleViewModel {
        SendScheduleViewModel(
            slots: sendScheduleSlots,
            clients: ClientsPreviewData.clients,
            now: monthStart,
            toastCenter: ToastCenter(),
            repository: FakeMessageTemplateRepository()
        )
    }

    static var monthTable: MonthTable {
        MonthTable.make(
            month: MonthGrid(containing: .now),
            slots: monthSlots,
            plans: monthPlans,
            events: CalendarsPreviewData.events(now: noon),
            guestName: { $0.note ?? $0.clientId.flatMap { monthClientNames[$0] } ?? "" },
            now: noon,
            currency: .pln
        )
    }

    static var monthTableBusiestDay: MonthTableDay {
        monthTable.days.max { $0.items.count < $1.items.count } ?? monthTable.days[0]
    }

    static var monthTableAroundToday: [MonthTableDay] {
        let days = monthTable.days
        let todayIndex = days.firstIndex(where: \.isToday) ?? 0

        return Array(days[max(0, todayIndex - 2)..<min(days.count, todayIndex + 3)])
    }

    private static let monthClientNames = [
        "client-olya": "Оля",
        "client-long": "@kateryna.nails.studio"
    ]

    private static let monthSlots: [Slot] = [
        Slot(id: "month-0900", date: today, time: "09:00", clientId: "client-olya"),
        Slot(id: "month-1100", date: today, time: "11:00", clientId: "client-long"),
        Slot(id: "month-1230", date: today, time: "12:30"),
        Slot(id: "month-1300", date: today, time: "13:00", clientId: "client-olya"),
        Slot(id: "month-1600", date: today, time: "16:00", note: "Мама"),
        Slot(id: "month-3-1000", date: dayId(3), time: "10:00", clientId: "client-long"),
        Slot(id: "month-3-1200", date: dayId(3), time: "12:00")
    ]

    private static let monthPlans: [PlanEvent] = [
        PlanEvent(id: "month-plan", date: today, startTime: "13:00", endTime: "14:30", templateId: "tpl-boxing", emoji: "🥊", name: "Бокс"),
        PlanEvent(id: "month-3-plan", date: dayId(3), startTime: "18:00", endTime: "19:00", templateId: "tpl-yoga", emoji: "🧘‍♀️", name: "Йога")
    ]

    private static func dailyPlans(_ start: String, _ end: String) -> [PlanEvent] {
        (1...31).map { day in
            PlanEvent(
                id: "daily-plan-\(day)",
                date: dayId(day),
                startTime: start,
                endTime: end,
                templateId: "tpl-boxing",
                emoji: "🥊",
                name: "Бокс"
            )
        }
    }

    private static func dailySlots(_ time: String) -> [Slot] {
        (1...31).map { day in
            Slot(id: "daily-slot-\(day)", date: dayId(day), time: time)
        }
    }

    private static var today: String {
        DateFormat.date.string(from: .now)
    }

    private static var monthStart: Date {
        MonthGrid(containing: .now).start
    }

    private static func dayId(_ day: Int) -> String {
        let date = DateFormat.calendar.date(byAdding: .day, value: day - 1, to: monthStart) ?? monthStart

        return DateFormat.date.string(from: date)
    }

    private static var noon: Date {
        DateFormat.dateTime.date(from: "\(today) 12:00") ?? .now
    }
}
#endif
