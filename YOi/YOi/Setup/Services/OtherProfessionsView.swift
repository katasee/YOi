import SwiftUI

struct OtherProfessionsView: View {
    @Bindable var model: ProfessionViewModel
    let onBack: (() -> Void)?
    let onChoose: (Profession?) -> Void

    var body: some View {
        let found = model.found

        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.otherProfessions.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.professions.title", accentKey: "setup.professions.accent")
                    .padding(.top, ProfessionMetrics.Spacing.titleTop)

                SearchField(text: $model.query, placeholderKey: "setup.professions.search")
                    .padding(.top, ProfessionMetrics.Spacing.tilesTop)

                if found.isEmpty == false {
                    list(found)
                        .padding(.top, ProfessionMetrics.Spacing.listTop)
                }
            }
        } footer: {
            SetupSecondaryButton(
                titleKey: "setup.professions.missing",
                action: { onChoose(nil) }
            )
        }
    }

    private func list(_ professions: [Profession]) -> some View {
        VStack(spacing: 0) {
            ForEach(professions) { profession in
                ProfessionRow(
                    profession: profession,
                    action: { onChoose(profession) }
                )

                if profession.id != professions.last?.id {
                    Color.hairline
                        .frame(height: SetupMetrics.Size.outline)
                }
            }
        }
        .padding(.horizontal, ProfessionMetrics.Spacing.rowHorizontal)
        .importCard(cornerRadius: ProfessionMetrics.Size.tileCorner)
    }
}

#if DEBUG
#Preview {
    OtherProfessionsView(
        model: ProfessionViewModel(catalog: SetupPreviewData.catalog, currency: .pln),
        onBack: {},
        onChoose: { _ in }
    )
    .preferredColorScheme(.dark)
}
#endif
