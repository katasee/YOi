import Foundation

#if DEBUG
enum OnlineBookingPreviewData {
    static let page = BookingPage(
        isEnabled: true,
        slug: "anna.studio",
        displayName: "Анна",
        specialty: "Бровістка",
        about: "Працюю з бровами шість років.",
        address: "Хрещатик 1, Київ",
        socials: [
            BookingSocial(network: .instagram, contact: "anna.studio"),
            BookingSocial(network: .viber, contact: "+380501234567")
        ]
    )

    @MainActor
    static func pushSetting(access: NotificationAccess = .granted) -> BookingPushSetting {
        BookingPushSetting(
            device: BookingPushDevice(registrar: FakePushRegistrar(), repository: FakeDeviceRepository()),
            scheduler: FakeNotificationScheduler(access: access),
            toastCenter: ToastCenter()
        )
    }
}
#endif
