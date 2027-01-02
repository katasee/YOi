import SwiftUI

struct SetupGlow: View {
    let color: Color
    let opacity: Double
    let diameter: CGFloat
    let offset: CGSize

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(opacity), color.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: diameter / 2
                )
            )
            .frame(width: diameter, height: diameter)
            .offset(offset)
            .allowsHitTesting(false)
    }
}

extension SetupGlow {
    static let welcome = SetupGlow(
        color: SetupPalette.glow,
        opacity: 0.75,
        diameter: 540,
        offset: CGSize(width: -75, height: -60)
    )
    static let benefits = SetupGlow(
        color: SetupPalette.glow,
        opacity: 0.65,
        diameter: 570,
        offset: CGSize(width: -90, height: -120)
    )
    static let importing = SetupGlow(
        color: SetupPalette.glow,
        opacity: 0.6,
        diameter: 570,
        offset: CGSize(width: -90, height: -200)
    )
    static let text = SetupGlow(
        color: SetupPalette.rose,
        opacity: 0.25,
        diameter: 520,
        offset: CGSize(width: 20, height: -200)
    )
    static let services = SetupGlow(
        color: SetupPalette.peach,
        opacity: 0.18,
        diameter: 520,
        offset: CGSize(width: 40, height: -220)
    )
    static let reading = SetupGlow(
        color: SetupPalette.glow,
        opacity: 0.8,
        diameter: 580,
        offset: CGSize(width: -90, height: -40)
    )
    static let review = SetupGlow(
        color: SetupPalette.peach,
        opacity: 0.2,
        diameter: 520,
        offset: CGSize(width: 40, height: -220)
    )
}

extension View {
    func setupBackground(_ glow: SetupGlow) -> some View {
        background {
            Color.background
                .overlay(alignment: .topLeading) {
                    glow
                }
                .clipped()
                .ignoresSafeArea()
        }
    }
}

#if DEBUG
#Preview {
    Color.clear
        .setupBackground(.welcome)
        .preferredColorScheme(.dark)
}
#endif
