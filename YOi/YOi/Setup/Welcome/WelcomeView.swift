import AuthenticationServices
import SwiftUI

struct WelcomeView: View {
    let isEnabled: Bool
    let onAppleRequest: (ASAuthorizationAppleIDRequest) -> Void
    let onAppleCompletion: (Result<ASAuthorization, Error>) -> Void
    let onGoogle: () -> Void
    let onEmail: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            WelcomeSchedulePreview()

            SetupTitle(
                titleKey: "setup.welcome.title",
                accentKey: "setup.welcome.accent",
                alignment: .center
            )
            .padding(.top, WelcomeMetrics.Spacing.titleTop)

            VStack(spacing: WelcomeMetrics.Spacing.buttons) {
                SocialSignInButtons(
                    isEnabled: isEnabled,
                    onAppleRequest: onAppleRequest,
                    onAppleCompletion: onAppleCompletion,
                    onGoogle: onGoogle
                )

                WelcomeEmailButton(action: onEmail)
                    .disabled(isEnabled == false)
            }
            .padding(.top, WelcomeMetrics.Spacing.buttonsTop)

            AuthConsentLink(alignment: .center)
                .padding(.top, WelcomeMetrics.Spacing.consentTop)
        }
        .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
        .padding(.top, SetupMetrics.Spacing.contentTop)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .setupBackground(.welcome)
    }
}

#if DEBUG
#Preview {
    WelcomeView(
        isEnabled: true,
        onAppleRequest: { _ in },
        onAppleCompletion: { _ in },
        onGoogle: {},
        onEmail: {}
    )
    .preferredColorScheme(.dark)
}
#endif
