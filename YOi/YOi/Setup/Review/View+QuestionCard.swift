import SwiftUI

extension View {
    func questionCard() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ReviewMetrics.Spacing.cardHorizontal)
            .padding(.vertical, ReviewMetrics.Spacing.cardVertical)
            .background {
                RoundedRectangle(cornerRadius: ReviewMetrics.Size.card)
                    .fill(SetupPalette.importCard)
                    .strokeBorder(SetupPalette.questionRing, lineWidth: ReviewMetrics.Size.ring)
            }
    }
}
