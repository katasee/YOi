import SwiftUI

struct ServiceTick: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .fill(isOn ? SetupPalette.peach : .clear)
            .strokeBorder(
                isOn ? SetupPalette.peach : SetupPalette.tickRing,
                lineWidth: SetupServicesMetrics.Size.outline
            )
            .frame(width: SetupServicesMetrics.Size.tick, height: SetupServicesMetrics.Size.tick)
            .overlay {
                Image(systemName: "checkmark")
                    .font(.elmsSans(.bold, SetupServicesMetrics.FontSize.tick))
                    .foregroundStyle(SetupPalette.onBookingIcon)
                    .opacity(isOn ? 1 : 0)
            }
    }
}

#if DEBUG
#Preview {
    HStack {
        ServiceTick(isOn: true)
        ServiceTick(isOn: false)
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
