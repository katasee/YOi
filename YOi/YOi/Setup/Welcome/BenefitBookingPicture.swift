import SwiftUI

struct BenefitBookingPicture: View {
    let isShown: Bool

    var body: some View {
        HStack(spacing: WelcomeMetrics.Spacing.banner) {
            Image(systemName: "calendar")
                .font(.elmsSans(.medium, WelcomeMetrics.FontSize.cardTitle))
                .foregroundStyle(SetupPalette.onBookingIcon)
                .frame(width: WelcomeMetrics.Size.bannerIcon, height: WelcomeMetrics.Size.bannerIcon)
                .background(
                    SetupPalette.bookingIcon,
                    in: .rect(cornerRadius: WelcomeMetrics.Size.bannerIconCornerRadius)
                )

            VStack(alignment: .leading, spacing: 0) {
                Text("setup.benefits.online.sampleTitle")
                    .font(.elmsSans(.semiBold, WelcomeMetrics.FontSize.bannerTitle))
                    .foregroundStyle(Color.ink)

                Text("setup.benefits.online.sampleText")
                    .font(.elmsSans(.regular, WelcomeMetrics.FontSize.bannerText))
                    .foregroundStyle(SetupPalette.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, WelcomeMetrics.Spacing.banner)
        .frame(maxWidth: .infinity, minHeight: WelcomeMetrics.Size.bannerHeight, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: WelcomeMetrics.Size.bannerCornerRadius)
                .fill(SetupPalette.benefitRaised)
                .strokeBorder(WelcomeMetrics.Glow.rim, lineWidth: SetupMetrics.Size.outline)
        }
        .scaleEffect(isShown ? 1 : WelcomeMetrics.AnimationStyle.dropScale)
        .offset(y: isShown ? 0 : WelcomeMetrics.AnimationStyle.dropOffset)
        .opacity(isShown ? 1 : 0)
        .animation(WelcomeMetrics.AnimationStyle.drop, value: isShown)
    }
}

#if DEBUG
#Preview {
    BenefitBookingPicture(isShown: true)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
