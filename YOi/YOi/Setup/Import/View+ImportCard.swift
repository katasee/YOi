import SwiftUI

extension View {
    func importCard(cornerRadius: CGFloat, isConnected: Bool = false) -> some View {
        background {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(SetupPalette.importCard)
                .strokeBorder(
                    isConnected ? Color.statusConfirmed : .white.opacity(SetupMetrics.outlineOpacity),
                    lineWidth: isConnected ? ImportMetrics.Size.ring : SetupMetrics.Size.outline
                )
        }
        .contentShape(.rect(cornerRadius: cornerRadius))
    }
}
