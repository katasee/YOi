import SwiftUI

struct ProfessionView: View {
    let model: ProfessionViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.profession.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.profession.title", accentKey: "setup.profession.accent")
                    .padding(.top, ProfessionMetrics.Spacing.titleTop)

                Text("setup.profession.subtitle")
                    .font(.elmsSans(.regular, ProfessionMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.text)
                    .padding(.top, ProfessionMetrics.Spacing.subtitleTop)

                LazyVGrid(columns: ProfessionMetrics.columns, spacing: ProfessionMetrics.Spacing.tiles) {
                    ForEach(model.professions) { profession in
                        tile(profession.id, name: profession.name)
                    }

                    tile(ProfessionViewModel.otherId, name: String(localized: "setup.profession.other"))
                }
                .padding(.top, ProfessionMetrics.Spacing.tilesTop)
            }
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                isEnabled: model.canContinue,
                action: onContinue
            )
        }
    }

    private func tile(_ id: String, name: String) -> some View {
        ProfessionTile(
            id: id,
            name: name,
            isSelected: model.selectedIds.contains(id),
            action: { model.toggle(id) }
        )
    }
}

#if DEBUG
#Preview {
    ProfessionView(
        model: ProfessionViewModel(professions: SetupPreviewData.professions, currency: .pln),
        onBack: {},
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
