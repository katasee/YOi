import SwiftUI

struct ProfessionCard: View {
    let profession: String
    let isConfirmed: Bool
    let onConfirm: () -> Void
    let onReject: () -> Void

    var body: some View {
        HStack(spacing: ReviewMetrics.Spacing.profession) {
            EmojiTile(emoji: "💇", size: .picked)

            Text("setup.review.profession \(profession)")
                .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.profession))
                .foregroundStyle(Color.ink)
                .lineLimit(2)
                .minimumScaleFactor(ReviewMetrics.textScale)
                .frame(maxWidth: .infinity, alignment: .leading)

            ReviewChoiceButton(
                title: Text("setup.review.yes"),
                isSelected: isConfirmed,
                fillsWidth: false,
                action: onConfirm
            )

            ReviewChoiceButton(
                title: Text("setup.review.no"),
                fillsWidth: false,
                action: onReject
            )
        }
        .padding(.leading, ReviewMetrics.Spacing.professionLeading)
        .padding(.trailing, ReviewMetrics.Spacing.professionTrailing)
        .padding(.vertical, ReviewMetrics.Spacing.card)
        .importCard(cornerRadius: ReviewMetrics.Size.card)
    }
}

#if DEBUG
#Preview {
    ProfessionCard(
        profession: "перукар",
        isConfirmed: true,
        onConfirm: {},
        onReject: {}
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
