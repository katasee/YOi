import Foundation

struct AppRepositories {
    let auth: AuthRepository
    let slots: SlotRepository
    let clients: ClientRepository
    let services: ServiceRepository
    let eventTemplates: EventTemplateRepository
    let events: EventRepository
    let messageTemplates: MessageTemplateRepository
    let monthlySummaries: MonthlySummaryRepository
    let onboarding: OnboardingRepository
    let currency: CurrencyRepository
    let bookingPage: BookingPageRepository
    let bookingNotifications: BookingNotificationRepository
    let devices: DeviceRepository
    let deviceCalendar: DeviceCalendarRepository
    let googleCalendar: GoogleCalendarRepository
    let notifications: NotificationScheduler
    let connection: ConnectionMonitor

    static var firestore: AppRepositories {
        AppRepositories(
            auth: FirebaseAuthRepository(),
            slots: FirestoreSlotRepository(),
            clients: FirestoreClientRepository(),
            services: FirestoreServiceRepository(),
            eventTemplates: FirestoreEventTemplateRepository(),
            events: FirestoreEventRepository(),
            messageTemplates: FirestoreMessageTemplateRepository(),
            monthlySummaries: FirestoreMonthlySummaryRepository(),
            onboarding: FirestoreOnboardingRepository(),
            currency: FirestoreCurrencyRepository(),
            bookingPage: ServerBookingPageRepository(),
            bookingNotifications: FirestoreBookingNotificationRepository(),
            devices: ServerDeviceRepository(),
            deviceCalendar: EventKitCalendarRepository(),
            googleCalendar: GoogleCalendarAPIRepository(),
            notifications: UserNotificationScheduler(),
            connection: NetworkConnectionMonitor()
        )
    }
}
