import SwiftUI

struct SetupHeader: View {
    let progress: Int?
    let onBack: (() -> Void)?

    var body: some View {
        HStack(spacing: SetupMetrics.Spacing.headerSpacing) {
            if let onBack {
                SetupRoundButton(
                    systemImage: "chevron.left",
                    labelKey: "setup.action.back",
                    action: onBack
                )
            }

            if let progress {
                HStack(spacing: SetupMetrics.Spacing.progressSpacing) {
                    ForEach(1...SetupScreen.progressSteps, id: \.self) { step in
                        Capsule()
                            .fill(step <= progress ? SetupPalette.rose : Color.raised)
                            .frame(height: SetupMetrics.Size.progressHeight)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: SetupMetrics.Size.backButton, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    SetupHeader(progress: 2, onBack: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
