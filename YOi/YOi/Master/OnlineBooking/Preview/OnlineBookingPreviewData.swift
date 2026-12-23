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
}
#endif
