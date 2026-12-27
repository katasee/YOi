import Foundation

#if DEBUG
extension AppRepositories {
    static func fake(now: Date = .now) -> AppRepositories {
        AppRepositories(
            auth: FakeAuthRepository(profile: fakeProfile),
            slots: FakeSlotRepository(slots: seededSlots(now: now)),
            clients: FakeClientRepository(clients: [seededClient(now: now)]),
            services: FakeServiceRepository(services: [seededService]),
            eventTemplates: FakeEventTemplateRepository(templates: [seededTemplate]),
            events: FakeEventRepository(),
            messageTemplates: FakeMessageTemplateRepository(),
            monthlySummaries: FakeMonthlySummaryRepository(),
            onboarding: FakeOnboardingRepository(),
            currency: FakeCurrencyRepository(),
            bookingPage: FakeBookingPageRepository(),
            bookingNotifications: FakeBookingNotificationRepository(),
            devices: FakeDeviceRepository(),
            deviceCalendar: FakeDeviceCalendarRepository(),
            googleCalendar: FakeGoogleCalendarRepository(),
            notifications: FakeNotificationScheduler(),
            connection: FakeConnectionMonitor()
        )
    }

    private static var fakeProfile: UserProfile {
        UserProfile(
            uid: "ui-test",
            name: "Test",
            email: "test@yoi.app",
            onboardingStep: OnboardingStep.finished.rawValue,
            currency: Currency.pln.rawValue
        )
    }

    private static var seededService: Service {
        Service(
            id: "manicure",
            name: "Manicure",
            price: 450,
            isActive: true,
            position: 0
        )
    }

    private static func seededClient(now: Date) -> Client {
        Client(
            id: "anna",
            name: "Anna",
            instagram: "anna.brows",
            createdAt: now
        )
    }

    private static var seededTemplate: EventTemplate {
        EventTemplate(id: "gym", emoji: "🏋️", name: "Gym")
    }

    private static func seededSlots(now: Date) -> [Slot] {
        let today = DateFormat.date.string(from: now)
        let nextDay = DateFormat.calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let tomorrow = DateFormat.date.string(from: nextDay)

        return [
            bookedSlot(date: today, time: "00:00"),
            bookedSlot(date: tomorrow, time: "13:00"),
            freeSlot(date: tomorrow, time: "15:00")
        ]
    }

    private static func freeSlot(date: String, time: String) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time
        )
    }

    private static func bookedSlot(date: String, time: String) -> Slot {
        Slot(
            id: Slot.documentId(date: date, time: time),
            date: date,
            time: time,
            clientId: "anna",
            serviceId: seededService.id,
            serviceName: seededService.name,
            servicePrice: seededService.price
        )
    }
}
#endif
