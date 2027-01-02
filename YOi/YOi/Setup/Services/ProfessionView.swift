import SwiftUI

struct ProfessionView: View {
    let tiles: [Profession]
    let onBack: (() -> Void)?
    let onChoose: (Profession) -> Void
    let onOther: () -> Void

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.profession.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.profession.title", accentKey: "setup.profession.accent")
                    .padding(.top, ProfessionMetrics.Spacing.titleTop)

                LazyVGrid(columns: ProfessionMetrics.columns, spacing: ProfessionMetrics.Spacing.tiles) {
                    ForEach(tiles) { profession in
                        ProfessionTile(
                            name: profession.name,
                            picture: "profession-\(profession.id)",
                            action: { onChoose(profession) }
                        )
                    }

                    ProfessionTile(
                        name: String(localized: "setup.profession.other"),
                        picture: "profession-other",
                        action: onOther
                    )
                }
                .padding(.top, ProfessionMetrics.Spacing.tilesTop)
            }
        } footer: {
            EmptyView()
        }
    }
}

#if DEBUG
#Preview {
    ProfessionView(
        tiles: SetupPreviewData.catalog?.tiles ?? [],
        onBack: {},
        onChoose: { _ in },
        onOther: {}
    )
    .preferredColorScheme(.dark)
}
#endif
