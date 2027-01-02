import SwiftUI

struct ReviewChoiceButton: View {
    let title: Text
    var isSelected = false
    var fillsWidth = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            title
                .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.choice))
                .foregroundStyle(isSelected ? SetupPalette.onPeach : Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(ReviewMetrics.textScale)
                .padding(.horizontal, ReviewMetrics.Spacing.choiceHorizontal)
                .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: ReviewMetrics.Size.choiceHeight)
                .background(isSelected ? SetupPalette.peach : SetupPalette.choice, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    HStack {
        ReviewChoiceButton(title: Text(verbatim: "16:00"), isSelected: true, action: {})

        ReviewChoiceButton(title: Text("setup.question.time.other"), action: {})
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
