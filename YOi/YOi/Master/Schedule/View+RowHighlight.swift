import SwiftUI

private struct RowHighlight: ViewModifier {
    let isOn: Bool

    private enum Layout {
        static let fillOpacity: Double = 0.1
        static let fade = Animation.easeInOut(duration: 0.4)
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: ScheduleMetrics.Size.rowCornerRadius)
                    .fill(Color.rowHighlight.opacity(Layout.fillOpacity))
                    .strokeBorder(Color.rowHighlight, lineWidth: ScheduleMetrics.Size.rowBorderWidth)
                    .opacity(isOn ? 1 : 0)
                    .allowsHitTesting(false)
                    .animation(Layout.fade, value: isOn)
            }
    }
}

extension View {
    func rowHighlight(_ isOn: Bool) -> some View {
        modifier(RowHighlight(isOn: isOn))
    }
}
