import SwiftUI

struct SetupSecondaryButton: View {
    let titleKey: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(titleKey)
                .font(.elmsSans(.semiBold, SetupMetrics.FontSize.button))
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, minHeight: SetupMetrics.Size.buttonHeight)
                .raisedSurface(.capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    SetupSecondaryButton(titleKey: "setup.import.skip", action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
