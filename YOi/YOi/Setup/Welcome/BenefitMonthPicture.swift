import SwiftUI

struct BenefitMonthPicture: View {
    let isShown: Bool

    private static let dayCount = 35
    private static let freeDays: Set<Int> = [0, 1, 2, 3, 6, 13, 20, 27, 34]

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: WelcomeMetrics.Spacing.monthCells),
        count: 7
    )

    var body: some View {
        LazyVGrid(columns: columns, spacing: WelcomeMetrics.Spacing.monthCells) {
            ForEach(0..<Self.dayCount, id: \.self) { index in
                let isFilled = Self.freeDays.contains(index) == false
                let isVisible = isFilled == false || isShown

                RoundedRectangle(cornerRadius: WelcomeMetrics.Size.monthCellCornerRadius)
                    .fill(isFilled ? SetupPalette.lilac : SetupPalette.emptyDay)
                    .frame(height: WelcomeMetrics.Size.monthCell)
                    .scaleEffect(isVisible ? 1 : WelcomeMetrics.AnimationStyle.popScale)
                    .opacity(isVisible ? 1 : 0)
                    .animation(WelcomeMetrics.AnimationStyle.pop(index), value: isShown)
            }
        }
    }
}

#if DEBUG
#Preview {
    BenefitMonthPicture(isShown: true)
        .frame(width: 140)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
