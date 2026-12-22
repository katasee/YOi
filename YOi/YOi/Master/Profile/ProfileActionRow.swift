import SwiftUI

struct ProfileActionRow: View {
    let titleKey: LocalizedStringKey
    let systemImage: String
    var tint: Color = .ink
    var showsChevron = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Image(systemName: systemImage)
                    .font(.elmsSans(.medium, ProfileMetrics.Size.rowIcon))
                    .frame(width: ProfileMetrics.Size.rowIconColumn)
                    .accessibilityHidden(true)

                Text(titleKey)
                    .font(.elmsSans(.semiBold, 15))

                Spacer(minLength: 0)

                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.elmsSans(.semiBold, ProfileMetrics.Size.chevron))
                        .foregroundStyle(Color.textTertiary)
                }
            }
            .foregroundStyle(tint)
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
