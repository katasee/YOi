import SwiftUI

struct ProfessionTile: View {
    let id: String
    let name: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: ProfessionMetrics.Spacing.tile) {
                Image("profession-\(id)")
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
            .overlay {
                RoundedRectangle(cornerRadius: ProfessionMetrics.Size.tileCorner)
                    .strokeBorder(SetupPalette.peach, lineWidth: ProfessionMetrics.Size.ring)
                    .opacity(isSelected ? 1 : 0)
            }
            .overlay(alignment: .topTrailing) {
                ReviewTick(isOn: true)
                    .opacity(isSelected ? 1 : 0)
            }
        }
        .buttonStyle(PressableButtonStyle())
        .animation(ProfessionMetrics.change, value: isSelected)
    }
}

#if DEBUG
#Preview {
    ProfessionTile(
        id: "nails",
        name: "Нігті",
        isSelected: true,
        action: {}
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
