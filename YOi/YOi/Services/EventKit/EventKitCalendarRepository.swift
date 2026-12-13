import CoreGraphics
import EventKit

private extension CGColor {
    var hexString: String {
        guard
            let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
            let color = converted(to: sRGB, intent: .defaultIntent, options: nil),
            let components = color.components,
            components.count >= 3
        else { return "" }

        let digits = components.prefix(3).map { component in
            let byte = min(max(Int((component * 255).rounded()), 0), 255)
            let hex = String(byte, radix: 16, uppercase: true)
            return hex.count == 1 ? "0" + hex : hex
        }

        return "#" + digits.joined()
    }
}

private extension EKCalendar {
    var externalCalendar: ExternalCalendar {
        ExternalCalendar(
            id: calendarIdentifier,
            name: title,
            account: source?.title ?? "",
            colorHex: cgColor?.hexString ?? "",
            isOwned: allowsContentModifications && type != .birthday && type != .subscription,
            source: .iPhone
        )
    }
}

private extension EKEvent {
    var isShown: Bool {
        guard status != .canceled else { return false }

        let me = attendees?.first(where: \.isCurrentUser)
        return me?.participantStatus != .declined
    }

    var externalDays: [ExternalEvent] {
        ExternalEvent.days(
            id: "\(calendar.calendarIdentifier)|\(eventIdentifier ?? "")|\(startDate.timeIntervalSince1970)",
            title: title ?? "",
            start: startDate,
            end: endDate,
            isAllDay: isAllDay,
            calendarName: calendar.title,
            colorHex: calendar.cgColor?.hexString ?? "",
            source: .iPhone
        )
    }
}

final class EventKitCalendarRepository: DeviceCalendarRepository, @unchecked Sendable {
    private let store = EKEventStore()

    var access: CalendarAccess {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: .granted
        case .notDetermined: .notDetermined
        default: .denied
        }
    }

    func requestAccess() async -> Bool {
        (try? await store.requestFullAccessToEvents()) ?? false
    }

    func calendars() -> [ExternalCalendar] {
        store.calendars(for: .event)
            .map(\.externalCalendar)
            .sorted { ($0.account, $0.name) < ($1.account, $1.name) }
    }

    @concurrent
    func events(calendarIds: Set<String>, from start: Date, to end: Date) async -> [ExternalEvent] {
        let calendars = store.calendars(for: .event).filter { calendarIds.contains($0.calendarIdentifier) }

        guard calendars.isEmpty == false else { return [] }

        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)

        return store.events(matching: predicate)
            .filter(\.isShown)
            .flatMap(\.externalDays)
    }

    func changes() -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream.makeStream(
            of: Void.self,
            bufferingPolicy: .bufferingNewest(1)
        )
        let observer = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: store,
            queue: nil
        ) { _ in
            continuation.yield()
        }
        continuation.onTermination = { _ in
            NotificationCenter.default.removeObserver(observer)
        }

        return stream
    }
}
