import SwiftUI

struct QuestionHeading: View {
    let title: Text
    let hintKey: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: ReviewMetrics.Spacing.questionText) {
            title
                .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.question))
                .foregroundStyle(Color.ink)

            Text(hintKey)
                .font(.elmsSans(.regular, ReviewMetrics.FontSize.hint))
                .foregroundStyle(SetupPalette.peach)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#if DEBUG
#Preview {
    QuestionHeading(title: Text(verbatim: "Катя, пт, 8 січня"), hintKey: "setup.question.time")
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
