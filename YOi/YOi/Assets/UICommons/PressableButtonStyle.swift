import SwiftUI

struct PressableButtonStyle: ButtonStyle {
    private enum Layout {
        static let pressedScale: CGFloat = 0.97
        static let pressedOpacity: Double = 0.75
        static let press = Animation.easeOut(duration: 0.12)
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Layout.pressedScale : 1)
            .opacity(configuration.isPressed ? Layout.pressedOpacity : 1)
            .animation(Layout.press, value: configuration.isPressed)
    }
}
