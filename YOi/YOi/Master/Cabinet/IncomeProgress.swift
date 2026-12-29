import SwiftUI

struct IncomeProgress: View {
    let share: Double

    var body: some View {
        bar
            .fill(gradient)
            .overlay { gloss }
            .frame(height: CabinetMetrics.Size.incomeBarHeight)
            .background(Color.wineSoft, in: .capsule)
    }

    private var bar: IncomeBar {
        IncomeBar(share: share)
    }

    private var gradient: LinearGradient {
        LinearGradient(
            colors: [Color.incomeBarStart, Color.wine],
            startPoint: .leading,
            endPoint: UnitPoint(x: min(share, 1), y: 0.5)
        )
    }

    @ViewBuilder
    private var gloss: some View {
        if share > 0 {
            if #available(iOS 26, *) {
                Color.clear
                    .glassEffect(.clear, in: bar)
            } else {
                bar
                    .stroke(
                        Color.white.opacity(CabinetMetrics.Opacity.incomeBarRim),
                        lineWidth: CabinetMetrics.Size.incomeBarRim
                    )
            }
        }
    }
}

#if DEBUG
#Preview {
    IncomeProgress(share: 0.6)
        .padding()
        .background(Color.background)
}
#endif
