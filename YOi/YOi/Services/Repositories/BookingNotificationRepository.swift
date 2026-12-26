protocol BookingNotificationRepository {
    func observeNotifications() -> AsyncThrowingStream<[BookingNotification], Error>
    func markSeen(ids: [String]) throws
}
