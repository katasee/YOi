import UserNotifications

struct UserNotificationScheduler: NotificationScheduler {
    private var center: UNUserNotificationCenter { .current() }

    func access() async -> NotificationAccess {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .notDetermined: .notDetermined
        case .denied: .denied
        @unknown default: .denied
        }
    }

    func requestAccess() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func replaceDigests(with notifications: [DigestNotification]) async {
        let kept = Set(notifications.map(\.id))
        let stale = await pendingDigestIds().filter { kept.contains($0) == false }
        center.removePendingNotificationRequests(withIdentifiers: stale)

        for notification in notifications {
            guard Task.isCancelled == false else { return }

            try? await center.add(request(for: notification))
        }
    }

    func removeDigests() async {
        center.removePendingNotificationRequests(withIdentifiers: await pendingDigestIds())
    }

    private func pendingDigestIds() async -> [String] {
        await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix(DigestNotification.idPrefix) }
    }

    private func request(for notification: DigestNotification) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default

        return UNNotificationRequest(
            identifier: notification.id,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: notification.fireDate, repeats: false)
        )
    }
}
