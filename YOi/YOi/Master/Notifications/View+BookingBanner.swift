import SwiftUI

private struct BookingBannerModifier: ViewModifier {
    let feed: BookingNotificationFeed
    let onOpen: (BookingBanner) -> Void

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                ZStack {
                    if let banner = feed.banner {
                        BookingBannerView(
                            banner: banner,
                            onOpen: { open(banner) },
                            onDismiss: feed.dismissBanner
                        )
                        .padding(.horizontal, BookingNotificationsMetrics.Spacing.bannerInset)
                        .padding(.top, BookingNotificationsMetrics.Spacing.bannerTopPadding)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .animation(.snappy, value: feed.banner)
            }
    }

    private func open(_ banner: BookingBanner) {
        feed.dismissBanner()
        onOpen(banner)
    }
}

extension View {
    func bookingBanner(
        _ feed: BookingNotificationFeed,
        onOpen: @escaping (BookingBanner) -> Void
    ) -> some View {
        modifier(BookingBannerModifier(feed: feed, onOpen: onOpen))
    }
}
