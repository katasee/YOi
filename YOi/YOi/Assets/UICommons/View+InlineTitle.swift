import SwiftUI

private struct InlineTitleModifier: ViewModifier {
    let title: Text

    private enum Layout {
        static let title: CGFloat = 17
    }

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarRole(.editor)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    title
                        .font(.elmsSans(.semiBold, Layout.title))
                        .foregroundStyle(Color.ink)
                }
            }
    }
}

extension View {
    func inlineTitle(_ title: Text) -> some View {
        modifier(InlineTitleModifier(title: title))
    }
}

#Preview {
    NavigationStack {
        Color.background
            .inlineTitle(Text("stats.title"))
    }
}
