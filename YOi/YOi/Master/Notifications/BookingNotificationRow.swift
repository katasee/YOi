import SwiftUI

struct BookingNotificationRow: View {
    let notification: BookingNotification
    let isNew: Bool
    let now: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: BookingNotificationsMetrics.Spacing.contentSpacing) {
                IconBadge(systemName: "calendar")

                VStack(alignment: .leading, spacing: BookingNotificationsMetrics.Spacing.lineSpacing) {
                    Text(verbatim: "\(notification.clientName) · \(notification.serviceName)")
                        .font(.elmsSans(.semiBold, BookingNotificationsMetrics.Size.rowTitle))
                        .foregroundStyle(Color.ink)

                    Text(verbatim: notification.whenText)
                        .font(.elmsSans(.regular, BookingNotificationsMetrics.Size.rowDetail))
                        .foregroundStyle(Color.textSecondary)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: BookingNotificationsMetrics.Spacing.ageSpacing) {
                    Text(verbatim: BookingNotificationAge.text(from: notification.createdAt, now: now))
                        .font(.elmsSans(.regular, BookingNotificationsMetrics.Size.rowAge))
                        .foregroundStyle(Color.textSecondary)

                    UnseenDot()
                        .opacity(isNew ? 1 : 0)
                }
                .fixedSize()
            }
            .cardSurface(
                padding: BookingNotificationsMetrics.Spacing.cardPadding,
                cornerRadius: BookingNotificationsMetrics.Size.rowCornerRadius
            )
            .contentShape(.rect)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    BookingNotificationRow(
        notification: NotificationPreviewData.notifications(now: .now)[0],
        isNew: true,
        now: .now,
        action: {}
    )
    .padding()
    .background(Color.background)
}
#endif
