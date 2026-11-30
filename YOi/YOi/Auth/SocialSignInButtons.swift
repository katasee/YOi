import AuthenticationServices
import SwiftUI

struct SocialSignInButtons: View {
    @Environment(\.colorScheme) private var colorScheme
    var isEnabled: Bool
    var onAppleRequest: (ASAuthorizationAppleIDRequest) -> Void
    var onAppleCompletion: (Result<ASAuthorization, Error>) -> Void
    var onGoogle: () -> Void

    var body: some View {
        VStack(spacing: AuthMetrics.Spacing.socialButtons) {
            appleButton
            googleButton
        }
        .disabled(isEnabled == false)
    }

    private var appleButton: some View {
        SignInWithAppleButton(
            .continue,
            onRequest: onAppleRequest,
            onCompletion: onAppleCompletion
        )
        .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
        .frame(height: AuthMetrics.Size.socialButtonHeight)
        .clipShape(.capsule)
        .id(colorScheme)
    }

    private var googleButton: some View {
        Button(action: onGoogle) {
            HStack(spacing: AuthMetrics.Spacing.googleLogoToTitle) {
                Image(.googleLogo)
                    .resizable()
                    .frame(width: AuthMetrics.Size.googleLogo, height: AuthMetrics.Size.googleLogo)

                Text("auth.action.continueWithGoogle")
                    .font(.elmsSans(.semiBold, AuthMetrics.FontSize.socialButton))
                    .foregroundStyle(Color.googleText)
                    .lineLimit(1)
                    .minimumScaleFactor(AuthMetrics.socialButtonTitleScale)
            }
            .frame(maxWidth: .infinity, minHeight: AuthMetrics.Size.socialButtonHeight)
            .background(Color.googleFill, in: .capsule)
            .overlay {
                Capsule()
                    .strokeBorder(Color.googleStroke, lineWidth: AuthMetrics.Size.googleOutline)
            }
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#Preview {
    SocialSignInButtons(
        isEnabled: true,
        onAppleRequest: { _ in },
        onAppleCompletion: { _ in },
        onGoogle: {}
    )
        .padding()
        .background(Color.background)
}
