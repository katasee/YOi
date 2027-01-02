import SwiftUI

struct ProfessionTile: View {
    let name: String
    let picture: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: ProfessionMetrics.Spacing.tile) {
                Image(picture)
                    .resizable()
                    .frame(width: ProfessionMetrics.Size.picture, height: ProfessionMetrics.Size.picture)

                Text(verbatim: name)
                    .font(.elmsSans(.semiBold, ProfessionMetrics.FontSize.tile))
                    .foregroundStyle(Color.ink)
                    .lineLimit(ProfessionMetrics.nameLines)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(ProfessionMetrics.textScale)
            }
            .padding(.horizontal, ProfessionMetrics.Spacing.tile)
            .frame(maxWidth: .infinity)
            .frame(height: ProfessionMetrics.Size.tileHeight)
            .importCard(cornerRadius: ProfessionMetrics.Size.tileCorner)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    ProfessionTile(name: "Нігті", picture: "profession-nails", action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
