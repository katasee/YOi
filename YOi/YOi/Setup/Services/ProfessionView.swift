import SwiftUI

struct ProfessionView: View {
    @Bindable var model: ProfessionViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SetupHeader(progress: SetupScreen.profession.progress, onBack: onBack)

            SetupTitle(titleKey: "setup.profession.title", accentKey: "setup.profession.accent")
                .padding(.top, ProfessionMetrics.titleTop)

            ProfessionWheel(names: names, selection: $model.selectedIndex)
                .frame(maxHeight: ProfessionMetrics.wheelHeight)
                .padding(.top, ProfessionMetrics.wheelTop)

            Spacer(minLength: 0)

            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                action: onContinue
            )
            .padding(.top, SetupMetrics.Spacing.footerTop)
            .padding(.bottom, SetupMetrics.Spacing.footerBottom)
        }
        .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
        .padding(.top, SetupMetrics.Spacing.contentTop)
        .setupBackground(.importing)
    }

    private var names: [String] {
        model.professions.map(\.name) + [String(localized: "setup.profession.other")]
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
