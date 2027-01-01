import SwiftUI

struct AuthConsentLink: View {
    var alignment = Alignment.leading

    @Environment(\.openURL) private var openURL

    var body: some View {
        Button(action: openPrivacyPolicy) {
            Text(consentText)
                .font(.elmsSans(.regular, AuthMetrics.FontSize.swap))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(alignment == .center ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(
                    maxWidth: .infinity,
                    minHeight: AuthMetrics.swapTapHeight,
                    alignment: alignment
                )
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var consentText: AttributedString {
        var policyName = AttributedString(localized: "auth.consent.link")
        policyName.foregroundColor = Color.wine
        policyName.underlineStyle = .single
        return AttributedString(localized: "auth.consent \(policyName)")
    }

    private func openPrivacyPolicy() {
        openURL(AppLinks.privacyPolicy)
    }
}

#if DEBUG
#Preview {
    AuthConsentLink()
        .padding()
        .background(Color.background)
}
#endif
