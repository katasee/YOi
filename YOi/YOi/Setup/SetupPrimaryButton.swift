import SwiftUI

struct SetupPrimaryButton: View {
    let titleKey: LocalizedStringKey
    var systemImage: String?
    var isEnabled = true
    let action: () -> Void

    private enum Layout {
        static let titleScale: CGFloat = 0.8
        static let shadowOpacity: Double = 0.35
        static let shadowRadius: CGFloat = 13
        static let shadowY: CGFloat = 10
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: SetupMetrics.Spacing.buttonSpacing) {
                Text(titleKey)
                    .font(.elmsSans(.semiBold, SetupMetrics.FontSize.button))
                    .lineLimit(1)
                    .minimumScaleFactor(Layout.titleScale)

                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.elmsSans(.semiBold, SetupMetrics.FontSize.arrow))
                }
            }
            .foregroundStyle(Color.onPrimary)
            .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
            .frame(maxWidth: .infinity, minHeight: SetupMetrics.Size.buttonHeight)
            .background {
                Capsule()
                    .fill(SetupPalette.button)
                    .strokeBorder(rim, lineWidth: SetupMetrics.Size.outline)
                    .shadow(
                        color: .black.opacity(Layout.shadowOpacity),
                        radius: Layout.shadowRadius,
                        y: Layout.shadowY
                    )
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isEnabled == false)
        .opacity(isEnabled ? 1 : SetupMetrics.disabledOpacity)
        .background(Color.background, in: .capsule)
    }

    private var rim: LinearGradient {
        LinearGradient(
            colors: [.white.opacity(SetupMetrics.rimOpacity), .white.opacity(SetupMetrics.outlineOpacity)],
            startPoint: .top,
            endPoint: .center
        )
    }
}

#if DEBUG
#Preview {
    SetupPrimaryButton(titleKey: "setup.benefits.action", systemImage: "arrow.right", action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
