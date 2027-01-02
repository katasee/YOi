import SwiftUI

struct ScanLine: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAtEnd = false

    private enum Layout {
        static let glowOpacity: Double = 0.7
        static let glowRadius: CGFloat = 12
    }

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(SetupPalette.accent)
                .frame(height: ImportMetrics.Size.scanHeight)
                .shadow(
                    color: SetupPalette.rose.opacity(Layout.glowOpacity),
                    radius: Layout.glowRadius
                )
                .padding(.horizontal, -ImportMetrics.Spacing.scanOverhang)
                .offset(y: proxy.size.height * position)
        }
        .allowsHitTesting(false)
        .onAppear(perform: start)
    }

    private var position: CGFloat {
        isAtEnd ? ImportMetrics.scanEnd : ImportMetrics.scanStart
    }

    private func start() {
        if reduceMotion {
            isAtEnd = true
        } else {
            withAnimation(ImportMetrics.scan) {
                isAtEnd = true
            }
        }
    }
}

#if DEBUG
#Preview {
    ScanLine()
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
