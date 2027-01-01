import SwiftUI

struct BenefitCard<Picture: View>: View {
    let titleKey: LocalizedStringKey
    let fill: LinearGradient
    let minHeight: CGFloat
    @ViewBuilder let picture: Picture

    var body: some View {
        VStack(alignment: .leading, spacing: WelcomeMetrics.Spacing.cardContent) {
            picture

            Spacer(minLength: 0)

            Text(titleKey)
                .font(.elmsSans(.semiBold, WelcomeMetrics.FontSize.cardTitle))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(WelcomeMetrics.Spacing.cardPadding)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: WelcomeMetrics.Size.cardCornerRadius)
                .fill(fill)
                .strokeBorder(
                    .white.opacity(SetupMetrics.outlineOpacity),
                    lineWidth: SetupMetrics.Size.outline
                )
        }
    }
}

#if DEBUG
#Preview {
    BenefitCard(
        titleKey: "setup.benefits.income",
        fill: SetupPalette.incomeCard,
        minHeight: WelcomeMetrics.Size.squareCardHeight
    ) {
        BenefitIncomePicture()
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
