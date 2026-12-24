import Foundation

struct PlanReplacement: ScheduleReplacement {
    let windows: [ShownWindow]
    let entries: [ConflictEntry]

    init?(
        _ conflicts: [WindowConflict],
        directory: ClientDirectory,
        currency: Currency
    ) {
        var seen = Set<String>()
        let overlapped = conflicts
            .filter { $0.level == .overlap }
            .map(\.window)
            .filter { seen.insert(Self.id(of: $0)).inserted }

        guard overlapped.isEmpty == false else { return nil }

        windows = overlapped.map { ShownWindow(id: Self.id(of: $0), isBooked: $0.isBooked) }
        entries = overlapped.map { window in
            ConflictEntry(
                id: Self.id(of: window),
                text: Self.text(
                    of: window,
                    directory: directory,
                    currency: currency
                )
            )
        }
    }

    var message: String {
        String(localized: "schedule.replace.windowsMessage")
    }

    private static func text(
        of window: Slot,
        directory: ClientDirectory,
        currency: Currency
    ) -> String {
        let details = window.guest.map { guest in
            [
                directory.name(for: guest),
                ServiceFormat.summary(
                    name: window.serviceName,
                    price: window.servicePrice,
                    currency: currency
                )
            ]
        } ?? [String(localized: "schedule.replace.freeWindow")]

        return ([DateFormat.displayTime(window.time)] + details)
            .filter { $0.isEmpty == false }
            .joined(separator: " · ")
    }

    private static func id(of window: Slot) -> String {
        window.id ?? Slot.documentId(date: window.date, time: window.time)
    }
}
