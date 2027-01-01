import SwiftUI

struct BenefitIncomePicture: View {
    private static let sampleIncome = 1160
    private static let pastBars: [CGFloat] = [16, 26, 20, 32]
    private static let currentBar: CGFloat = 44

    private let currency = Currency.regional(Locale.current.region)

    var body: some View {
        VStack(alignment: .leading, spacing: WelcomeMetrics.Spacing.barsTop) {
            Text(ServiceFormat.price(Self.sampleIncome, currency: currency))
                .font(.elmsSans(.bold, WelcomeMetrics.FontSize.income))
                .foregroundStyle(SetupPalette.peach)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            HStack(alignment: .bottom, spacing: WelcomeMetrics.Spacing.bars) {
                ForEach(Self.pastBars, id: \.self) { height in
                    RoundedRectangle(cornerRadius: WelcomeMetrics.Size.barCornerRadius)
                        .fill(SetupPalette.pastIncomeBar)
                        .frame(height: height)
                }

                RoundedRectangle(cornerRadius: WelcomeMetrics.Size.barCornerRadius)
                    .fill(SetupPalette.incomeBar)
                    .frame(height: Self.currentBar)
            }
            .frame(height: WelcomeMetrics.Size.barsHeight, alignment: .bottom)
        }
    }
}

#if DEBUG
#Preview {
    BenefitIncomePicture()
        .frame(width: 140)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
