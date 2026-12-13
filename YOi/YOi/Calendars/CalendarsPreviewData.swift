import Foundation

#if DEBUG
enum CalendarsPreviewData {
    static let googleAccount = "kate@gmail.com"

    static let unavailableSources: [CalendarSource] = []

    static let calendars: [ExternalCalendar] = [
        ExternalCalendar(id: "iphone-home", name: "Дім", account: "iCloud", colorHex: "#FF9500", isOwned: true, source: .iPhone),
        ExternalCalendar(id: "iphone-work", name: "Робота", account: "Outlook", colorHex: "#5856D6", isOwned: true, source: .iPhone),
        ExternalCalendar(id: "iphone-birthdays", name: "Дні народження", account: "iCloud", colorHex: "#8E8E93", isOwned: false, source: .iPhone),
        ExternalCalendar(id: "google-main", name: googleAccount, account: googleAccount, colorHex: "#039BE5", isOwned: true, source: .google),
        ExternalCalendar(id: "google-family", name: "Сім'я", account: googleAccount, colorHex: "#0B8043", isOwned: true, source: .google),
        ExternalCalendar(id: "google-holidays", name: "Свята в Україні", account: googleAccount, colorHex: "#8E24AA", isOwned: false, source: .google)
    ]

    static func events(now: Date) -> [ExternalEvent] {
        let today = DateFormat.date.string(from: now)
        let tomorrowDate = DateFormat.calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let tomorrow = DateFormat.date.string(from: tomorrowDate)

        return [
            ExternalEvent(id: "dentist", title: "Стоматолог", date: today, timing: .timed(start: "10:30", end: "11:30"), calendarName: googleAccount, colorHex: "#039BE5", source: .google),
            ExternalEvent(id: "birthday", title: "День народження Олі", date: today, timing: .allDay, calendarName: "Дні народження", colorHex: "#8E8E93", source: .iPhone),
            ExternalEvent(id: "school", title: "Збори в школі", date: today, timing: .timed(start: "16:00", end: "17:00"), calendarName: "Сім'я", colorHex: "#0B8043", source: .google),
            ExternalEvent(id: "busy", title: "", date: tomorrow, timing: .timed(start: "13:00", end: "14:00"), calendarName: "Робота", colorHex: "#5856D6", source: .iPhone)
        ]
    }

    static var eventItems: [ExternalEventItem] {
        events(now: noon).compactMap { event in
            guard case .timed(let start, let end) = event.timing else { return nil }

            return ExternalEventItem(
                event: event,
                start: start,
                end: end,
                now: noon
            )
        }
    }

    static var allDayItems: [AllDayEventItem] {
        events(now: noon)
            .filter { $0.timing == .allDay }
            .map { AllDayEventItem(event: $0, now: noon) }
    }

    private static var noon: Date {
        DateFormat.calendar.date(bySettingHour: 12, minute: 0, second: 0, of: .now) ?? .now
    }
}
#endif
