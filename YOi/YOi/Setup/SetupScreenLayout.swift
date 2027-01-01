import SwiftUI

struct SetupScreenLayout<Content: View, Footer: View>: View {
    private let glow: SetupGlow
    private let content: Content
    private let footer: Footer

    init(
        glow: SetupGlow,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.glow = glow
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
                .padding(.top, SetupMetrics.Spacing.contentTop)
                .padding(.bottom, SetupMetrics.Spacing.contentBottom)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footer
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
                .padding(.top, SetupMetrics.Spacing.footerTop)
                .padding(.bottom, SetupMetrics.Spacing.footerBottom)
                .background {
                    LinearGradient(
                        colors: [Color.background.opacity(0), Color.background],
                        startPoint: .top,
                        endPoint: .center
                    )
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                }
        }
        .setupBackground(glow)
    }
}

#if DEBUG
#Preview {
    SetupScreenLayout(glow: .benefits) {
        SetupTitle(titleKey: "setup.benefits.title", accentKey: "setup.benefits.accent")
    } footer: {
        SetupPrimaryButton(titleKey: "setup.benefits.action", systemImage: "arrow.right", action: {})
    }
    .preferredColorScheme(.dark)
}
#endif
