import SwiftUI

struct ImportSourceCardLabel: View {
    let titleKey: LocalizedStringKey
    let subtitleKey: LocalizedStringKey
    let systemImage: String

    var body: some View {
        HStack(spacing: ImportMetrics.Spacing.cardIcon) {
            Image(systemName: systemImage)
                .font(.elmsSans(.regular, ImportMetrics.FontSize.cardIcon))
                .foregroundStyle(SetupPalette.rose)
                .frame(width: ImportMetrics.Size.cardIconWidth)

            VStack(alignment: .leading, spacing: ImportMetrics.Spacing.cardText) {
                Text(titleKey)
                    .font(.elmsSans(.semiBold, ImportMetrics.FontSize.cardTitle))
                    .foregroundStyle(Color.ink)

                Text(subtitleKey)
                    .font(.elmsSans(.regular, ImportMetrics.FontSize.cardSubtitle))
                    .foregroundStyle(SetupPalette.note)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.elmsSans(.semiBold, ImportMetrics.FontSize.chevron))
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.horizontal, ImportMetrics.Spacing.cardPadding)
        .frame(minHeight: ImportMetrics.Size.cardHeight)
        .importCard(cornerRadius: ImportMetrics.Size.cardCorner)
    }
}

struct ImportSourceCard: View {
    let titleKey: LocalizedStringKey
    let subtitleKey: LocalizedStringKey
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ImportSourceCardLabel(
                titleKey: titleKey,
                subtitleKey: subtitleKey,
                systemImage: systemImage
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    ImportSourceCard(
        titleKey: "setup.import.photo.title",
        subtitleKey: "setup.import.photo.subtitle",
        systemImage: "camera",
        action: {}
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
