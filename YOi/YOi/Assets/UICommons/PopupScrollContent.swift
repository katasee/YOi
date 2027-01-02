import SwiftUI

private enum PopupScrollLayout {
    static let shadowInset: CGFloat = 8
}

struct PopupScrollContent<Content: View>: View {
    @ViewBuilder let content: Content

    @State private var contentHeight: CGFloat?

    var body: some View {
        ScrollView {
            content
                .padding(PopupScrollLayout.shadowInset)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    contentHeight = height
                }
        }
        .frame(maxHeight: contentHeight)
        .opacity(contentHeight == nil ? 0 : 1)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .padding(-PopupScrollLayout.shadowInset)
    }
}
