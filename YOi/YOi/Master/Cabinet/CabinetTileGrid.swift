import SwiftUI

struct CabinetTileGrid: View {
    let statuses: [CabinetTile: CabinetTileStatus]
    let onOpen: (CabinetTile) -> Void

    var body: some View {
        Grid(
            horizontalSpacing: CabinetMetrics.Spacing.cardSpacing,
            verticalSpacing: CabinetMetrics.Spacing.cardSpacing
        ) {
            GridRow {
                card(.services)
                    .onboardingTarget(.servicesTile)
                card(.plans)
            }

            GridRow {
                card(.calendars)
                card(.digest)
            }
        }
    }

    private func card(_ tile: CabinetTile) -> some View {
        CabinetTileCard(
            tile: tile,
            status: statuses[tile],
            onOpen: onOpen
        )
    }
}

#if DEBUG
#Preview {
    CabinetTileGrid(statuses: CabinetPreviewData.working.statuses, onOpen: { _ in })
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .background(Color.background)
}
#endif
