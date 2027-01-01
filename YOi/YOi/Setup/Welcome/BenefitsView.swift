import SwiftUI

struct BenefitsView: View {
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        SetupScreenLayout(glow: .benefits) {
            VStack(alignment: .leading, spacing: WelcomeMetrics.Spacing.benefitsTop) {
                SetupTitle(titleKey: "setup.benefits.title", accentKey: "setup.benefits.accent")

                cards
            }
            .padding(.top, WelcomeMetrics.Spacing.benefitsTitleTop)
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.benefits.action",
                systemImage: "arrow.right",
                action: onContinue
            )
        }
        .onAppear {
            hasAppeared = true
        }
    }

    private var isShown: Bool {
        reduceMotion || hasAppeared
    }

    private var cards: some View {
        VStack(spacing: WelcomeMetrics.Spacing.cards) {
            BenefitCard(
                titleKey: "setup.benefits.online",
                fill: SetupPalette.bookingCard,
                minHeight: WelcomeMetrics.Size.wideCardHeight
            ) {
                BenefitBookingPicture(isShown: isShown)
            }

            HStack(spacing: WelcomeMetrics.Spacing.cards) {
                BenefitCard(
                    titleKey: "setup.benefits.month",
                    fill: SetupPalette.monthCard,
                    minHeight: WelcomeMetrics.Size.squareCardHeight
                ) {
                    BenefitMonthPicture(isShown: isShown)
                }

                BenefitCard(
                    titleKey: "setup.benefits.income",
                    fill: SetupPalette.incomeCard,
                    minHeight: WelcomeMetrics.Size.squareCardHeight
                ) {
                    BenefitIncomePicture()
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            BenefitCard(
                titleKey: "setup.benefits.clients",
                fill: SetupPalette.card,
                minHeight: WelcomeMetrics.Size.clientsCardHeight
            ) {
                BenefitClientsPicture()
            }
        }
    }
}

#if DEBUG
#Preview {
    BenefitsView(onContinue: {})
        .preferredColorScheme(.dark)
}
#endif
