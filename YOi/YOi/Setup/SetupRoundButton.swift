import SwiftUI

struct SetupRoundButton: View {
    let systemImage: String
    let labelKey: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.elmsSans(.semiBold, SetupMetrics.FontSize.back))
                .foregroundStyle(Color.ink)
                .frame(width: SetupMetrics.Size.backButton, height: SetupMetrics.Size.backButton)
                .raisedSurface(.circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(Text(labelKey))
    }
}

#if DEBUG
#Preview {
    SetupRoundButton(systemImage: "chevron.left", labelKey: "setup.action.back", action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
