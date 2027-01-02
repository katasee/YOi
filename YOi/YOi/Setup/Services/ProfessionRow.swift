import SwiftUI

struct ProfessionRow: View {
    let profession: Profession
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: ProfessionMetrics.Spacing.row) {
                Text(verbatim: profession.emoji)
                    .font(.elmsSans(.regular, ProfessionMetrics.FontSize.emoji))

                Text(verbatim: profession.name)
                    .font(.elmsSans(.semiBold, ProfessionMetrics.FontSize.row))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(ProfessionMetrics.textScale)

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.elmsSans(.semiBold, ProfessionMetrics.FontSize.chevron))
                    .foregroundStyle(SetupPalette.note)
            }
            .frame(minHeight: ProfessionMetrics.Size.rowHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview {
    if let profession = SetupPreviewData.catalog?.others.first {
        ProfessionRow(profession: profession, action: {})
            .padding()
            .background(Color.background)
            .preferredColorScheme(.dark)
    }
}
#endif
