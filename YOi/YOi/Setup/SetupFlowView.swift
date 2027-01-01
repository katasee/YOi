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

    private var screen: some View {
        SetupScreenLayout(glow: .importing) {
            SetupHeader(progress: flow.screen.progress, onBack: back)
        } footer: {
            EmptyView()
        }
    }
}

#if DEBUG
#Preview {
    SetupFlowView(flow: SetupFlow())
}
#endif
