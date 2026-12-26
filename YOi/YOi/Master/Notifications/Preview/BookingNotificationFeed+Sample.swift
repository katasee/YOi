import Foundation

#if DEBUG
extension BookingNotificationFeed {
    private static let sampleArgument = "-sampleNotifications"

    func playSampleIfAsked() async {
        guard ProcessInfo.processInfo.arguments.contains(Self.sampleArgument) else { return }

        let sample = NotificationPreviewData.notifications(now: .now)
        receive(Array(sample.prefix(1)))

        guard (try? await Task.sleep(for: .seconds(10))) != nil else { return }

        receive(sample)
    }
}
#endif
