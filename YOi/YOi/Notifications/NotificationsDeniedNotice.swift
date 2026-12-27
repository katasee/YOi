import SwiftUI

struct NotificationsDeniedNotice: View {
    let textKey: LocalizedStringKey

    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: NotificationsMetrics.Spacing.deniedSpacing) {
            Image(systemName: "bell.slash")
                .font(.elmsSans(.semiBold, NotificationsMetrics.Size.deniedIcon))
                .foregroundStyle(Color.destructive)

            VStack(alignment: .leading, spacing: NotificationsMetrics.Spacing.deniedSpacing) {
                Text(textKey)
                    .font(.elmsSans(.regular, NotificationsMetrics.Size.footer))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Button("profile.digest.openSettings", action: openSettings)
                    .font(.elmsSans(.semiBold, NotificationsMetrics.Size.footer))
                    .foregroundStyle(Color.accentColor)
            }

            Spacer(minLength: 0)
        }
        .padding(NotificationsMetrics.Spacing.deniedPadding)
        .background(Color.destructiveSoft, in: .rect(cornerRadius: ProfileMetrics.Size.cardCornerRadius))
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}

#if DEBUG
#Preview {
    NotificationsDeniedNotice(textKey: "profile.digest.denied")
        .padding()
        .background(Color.background)
}
#endif
