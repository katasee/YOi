import SwiftUI

struct BookingNotificationsView: View {
    let feed: BookingNotificationFeed
    let onOpen: (BookingNotification) -> Void

    var body: some View {
        TimelineView(.everyMinute) { context in
            list(
                BookingNotificationSections(feed.notifications, now: context.date),
                now: context.date
            )
        }
        .overlay {
            ListStatusOverlay(
                hasLoaded: feed.hasLoaded,
                isEmpty: feed.notifications.isEmpty,
                titleKey: feed.hasFailed ? "notifications.loadFailed.title" : "notifications.empty.title",
                messageKey: feed.hasFailed ? "notifications.loadFailed.message" : "notifications.empty.message",
                hasFailed: feed.hasFailed
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("notifications.title")
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
        .onAppear(perform: feed.listOpened)
        .onDisappear(perform: feed.listClosed)
    }

    private func list(_ sections: BookingNotificationSections, now: Date) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: BookingNotificationsMetrics.Spacing.rowSpacing) {
                BookingNotificationsSection(
                    titleKey: "notifications.section.today",
                    notifications: sections.today,
                    now: now,
                    isNew: feed.isNew,
                    onOpen: onOpen
                )

                BookingNotificationsSection(
                    titleKey: "notifications.section.earlier",
                    notifications: sections.earlier,
                    now: now,
                    isNew: feed.isNew,
                    onOpen: onOpen
                )
            }
            .padding(.horizontal, BookingNotificationsMetrics.Spacing.horizontalPadding)
            .padding(.top, BookingNotificationsMetrics.Spacing.contentTopPadding)
            .padding(.bottom, BookingNotificationsMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var feed = BookingNotificationFeed(
        repository: FakeBookingNotificationRepository(
            notifications: NotificationPreviewData.notifications(now: .now)
        )
    )

    NavigationStack {
        BookingNotificationsView(feed: feed, onOpen: { _ in })
    }
    .task { await feed.observe() }
}
#endif
