import SwiftUI

struct WelcomeEmailButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: WelcomeMetrics.Spacing.emailIcon) {
                Image(systemName: "envelope")

                Text("setup.welcome.email")
            }
            .font(.elmsSans(.semiBold, WelcomeMetrics.FontSize.email))
            .foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity, minHeight: AuthMetrics.Size.socialButtonHeight)
            .raisedSurface(.capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    WelcomeEmailButton(action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
