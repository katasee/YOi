import SwiftUI

struct BookingNotificationsSection: View {
    let titleKey: LocalizedStringKey
    let notifications: [BookingNotification]
    let now: Date
    let isNew: (String) -> Bool
    let onOpen: (BookingNotification) -> Void

    var body: some View {
        if notifications.isEmpty == false {
            SectionLabel(titleKey: titleKey)
                .padding(.top, BookingNotificationsMetrics.Spacing.sectionTopPadding)

            ForEach(notifications) { notification in
                BookingNotificationRow(
                    notification: notification,
                    isNew: isNew(notification.id),
                    now: now,
                    action: { onOpen(notification) }
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading) {
        BookingNotificationsSection(
            titleKey: "notifications.section.today",
            notifications: NotificationPreviewData.notifications(now: .now),
            now: .now,
            isNew: { _ in true },
            onOpen: { _ in }
        )
    }
    .padding()
    .background(Color.background)
}
#endif
