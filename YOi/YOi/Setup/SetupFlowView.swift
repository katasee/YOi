import SwiftUI

struct SetupFlowView: View {
    @State private var flow: SetupFlow

    init(flow: SetupFlow) {
        _flow = State(initialValue: flow)
    }

    var body: some View {
        ZStack {
            screen
                .id(flow.screen)
                .transition(.opacity)
        }
        .animation(SetupMetrics.screenFade, value: flow.screen)
        .preferredColorScheme(.dark)
    }

    private var back: (() -> Void)? {
        guard flow.canGoBack else { return nil }

        return { flow.goBack() }
    }

    @ViewBuilder
    private var screen: some View {
        switch flow.screen {
        case .welcome:
            WelcomeView(
                isEnabled: true,
                onAppleRequest: { _ in },
                onAppleCompletion: { _ in openBenefits() },
                onGoogle: openBenefits,
                onEmail: openBenefits
            )
        case .benefits:
            BenefitsView(onContinue: openImport)
        default:
            SetupScreenLayout(glow: .importing) {
                SetupHeader(progress: flow.screen.progress, onBack: back)
            } footer: {
                EmptyView()
            }
        }
    }

    private func openBenefits() {
        flow.open(.benefits)
    }

    private func openImport() {
        flow.open(.importing)
    }
}

#if DEBUG
#Preview {
    SetupFlowView(flow: SetupFlow())
}
#endif
