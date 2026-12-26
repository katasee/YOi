import SwiftUI

struct OfflineStrip: View {
    private enum Layout {
        static let icon: CGFloat = 18
        static let title: CGFloat = 14
        static let message: CGFloat = 13
        static let spacing: CGFloat = 12
        static let lineSpacing: CGFloat = 1
        static let horizontalPadding: CGFloat = 14
        static let verticalPadding: CGFloat = 12
        static let cornerRadius: CGFloat = 14
    }

    var body: some View {
        HStack(spacing: Layout.spacing) {
            Image(systemName: "wifi.slash")
                .font(.elmsSans(.medium, Layout.icon))
                .foregroundStyle(Color.warning)

            VStack(alignment: .leading, spacing: Layout.lineSpacing) {
                Text("schedule.offline.title")
                    .font(.elmsSans(.semiBold, Layout.title))
                    .foregroundStyle(Color.warning)

                Text("schedule.offline.message")
                    .font(.elmsSans(.regular, Layout.message))
                    .foregroundStyle(Color.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Layout.horizontalPadding)
        .padding(.vertical, Layout.verticalPadding)
        .background(Color.warningSoft, in: .rect(cornerRadius: Layout.cornerRadius))
    }
}

#if DEBUG
#Preview {
    OfflineStrip()
        .padding()
        .background(Color.background)
}
#endif
