enum NotificationAccess {
    case notDetermined
    case granted
    case denied
}

protocol NotificationScheduler: Sendable {
    func access() async -> NotificationAccess
    func requestAccess() async -> Bool
    func replaceDigests(with notifications: [DigestNotification]) async
    func removeDigests() async
}
