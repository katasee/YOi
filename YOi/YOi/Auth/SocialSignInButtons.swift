import AuthenticationServices
import SwiftUI

private struct EmailDivider: View {
    var body: some View {
        HStack(spacing: AuthMetrics.Spacing.dividerLabel) {
            line

            Text("auth.divider.email")
                .font(.elmsSans(.regular, AuthMetrics.FontSize.divider))
                .foregroundStyle(Color.textSecondary)

            line
        }
        .padding(.vertical, AuthMetrics.Spacing.dividerVertical)
    }

    private var line: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(height: AuthMetrics.Size.dividerLine)
    }
}

struct SocialSignInButtons: View {
    @Environment(\.colorScheme) private var colorScheme
    var onGoogle: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: AuthMetrics.Spacing.socialButtons) {
                appleButton
                googleButton
            }

            EmailDivider()
        }
    }

    private var appleButton: some View {
        SignInWithAppleButton(.continue, onRequest: { _ in }, onCompletion: { _ in })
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
                    .minimumScaleFactor(AuthMetrics.FontSize.socialButtonScale)
            }
            .frame(maxWidth: .infinity, minHeight: AuthMetrics.Size.socialButtonHeight)
            .background(Color.googleFill, in: .capsule)
            .overlay {
                Capsule()
                    .strokeBorder(Color.googleStroke, lineWidth: AuthMetrics.Size.googleOutline)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#Preview {
    SocialSignInButtons(onGoogle: {})
        .padding()
        .background(Color.background)
}
