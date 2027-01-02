import SwiftUI

struct BenefitMonthPicture: View {
    let isShown: Bool

    private static let dayCount = 35
    private static let weekLength = 7
    private static let freeDays: Set<Int> = [0, 1, 2, 3, 6, 13, 20, 27, 34]

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: WelcomeMetrics.Spacing.monthCells),
        count: weekLength
    )

    var body: some View {
        LazyVGrid(columns: columns, spacing: WelcomeMetrics.Spacing.monthCells) {
            ForEach(0..<Self.dayCount, id: \.self) { index in
                let isFilled = Self.freeDays.contains(index) == false
                let isVisible = isFilled == false || isShown

                RoundedRectangle(cornerRadius: WelcomeMetrics.Size.monthCellCornerRadius)
                    .fill(isFilled ? color(at: index) : SetupPalette.benefitRaised)
                    .frame(height: WelcomeMetrics.Size.monthCell)
                    .scaleEffect(isVisible ? 1 : WelcomeMetrics.AnimationStyle.popScale)
                    .opacity(isVisible ? 1 : 0)
                    .animation(WelcomeMetrics.AnimationStyle.pop(index), value: isShown)
            }
        }
    }

    private func color(at index: Int) -> Color {
        let diagonal = index / Self.weekLength + index % Self.weekLength
        return SetupPalette.monthDays[diagonal - 1]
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
