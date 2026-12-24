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
                hasLoaded: true,
                isEmpty: feed.notifications.isEmpty,
                titleKey: "notifications.empty.title",
                messageKey: "notifications.empty.message"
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
    @Previewable @State var feed = BookingNotificationFeed()

    NavigationStack {
        BookingNotificationsView(feed: feed, onOpen: { _ in })
    }
    .onAppear { feed.receive(NotificationPreviewData.notifications(now: .now)) }
}
#endif
