import SwiftUI

struct ProfessionView: View {
    @Bindable var model: ProfessionViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    @State private var isScrolling = false
    @State private var continuesWhenStopped = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SetupHeader(progress: SetupScreen.profession.progress, onBack: onBack)

            SetupTitle(titleKey: "setup.profession.title", accentKey: "setup.profession.accent")
                .padding(.top, ProfessionMetrics.titleTop)

            ProfessionWheel(
                names: names,
                selection: $model.selectedIndex,
                isScrolling: $isScrolling
            )
                .frame(maxHeight: ProfessionMetrics.wheelHeight)
                .padding(.top, ProfessionMetrics.wheelTop)

            Spacer(minLength: 0)

            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                action: proceed
            )
            .padding(.top, SetupMetrics.Spacing.footerTop)
            .padding(.bottom, SetupMetrics.Spacing.footerBottom)
        }
        .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
        .padding(.top, SetupMetrics.Spacing.contentTop)
        .setupBackground(.importing)
        .onChange(of: isScrolling, finishWaiting)
    }

    private func proceed() {
        if isScrolling {
            continuesWhenStopped = true
        } else {
            onContinue()
        }
    }

    private func finishWaiting() {
        guard isScrolling == false, continuesWhenStopped else { return }

        continuesWhenStopped = false
        onContinue()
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
