import SwiftUI

struct ReviewTick: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.elmsSans(.regular, ReviewMetrics.FontSize.tick))
            .foregroundStyle(isOn ? SetupPalette.peach : SetupPalette.note)
            .frame(width: ReviewMetrics.Size.tick, height: ReviewMetrics.Size.tick)
            .contentShape(.rect)
    }
}

#if DEBUG
#Preview {
    HStack {
        ReviewTick(isOn: true)

        ReviewTick(isOn: false)
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
