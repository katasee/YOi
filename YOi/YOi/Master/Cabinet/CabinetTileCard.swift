import SwiftUI

struct CabinetTileCard: View {
    let tile: CabinetTile
    let status: CabinetTileStatus?
    let onOpen: (CabinetTile) -> Void

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: CabinetMetrics.Spacing.rowTextSpacing) {
                CabinetIcon(systemImage: tile.systemImage, isActive: status?.tone == .active)

                Spacer(minLength: CabinetMetrics.Spacing.rowSpacing)

                Text(tile.titleKey)
                    .font(.elmsSans(.semiBold, CabinetMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)

                Text(verbatim: status?.text ?? " ")
                    .font(.elmsSans(.medium, CabinetMetrics.Size.status))
                    .foregroundStyle(status?.tone.color ?? Color.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .lineLimit(CabinetMetrics.Size.tileLineLimit)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: CabinetMetrics.Size.tileMinHeight - CabinetMetrics.Spacing.tilePadding * 2)
            .cardSurface(
                padding: CabinetMetrics.Spacing.tilePadding,
                cornerRadius: CabinetMetrics.Size.cardCornerRadius,
                fillsHeight: true
            )
            .contentShape(.rect(cornerRadius: CabinetMetrics.Size.cardCornerRadius))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func open() {
        onOpen(tile)
    }
}

#if DEBUG
#Preview {
    CabinetTileCard(
        tile: .calendars,
        status: CabinetPreviewData.working.statuses[.calendars],
        onOpen: { _ in }
    )
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .background(Color.background)
}
#endif
