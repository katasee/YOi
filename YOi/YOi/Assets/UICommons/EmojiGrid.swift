import SwiftUI

struct EmojiGrid: View {
    let choices: [String]
    let selection: String?
    let onSelect: (String) -> Void

    @State private var position = ScrollPosition(idType: String.self)

    private enum Layout {
        static let columns = 5
        static let cell: CGFloat = 44
        static let cellCornerRadius: CGFloat = 14
        static let glyph: CGFloat = 22
        static let visibleHeight: CGFloat = 178
        static let spacing: CGFloat = 8
        static let shadowInset: CGFloat = 6
    }

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: Layout.spacing),
        count: Layout.columns
    )

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Layout.spacing) {
                ForEach(choices, id: \.self) { emoji in
                    Button { onSelect(emoji) } label: {
                        cell(emoji)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(emoji == selection ? .isSelected : [])
                }
            }
            .scrollTargetLayout()
            .padding(Layout.shadowInset)
            .glassEffectGroup()
        }
        .frame(height: Layout.visibleHeight)
        .scrollIndicators(.hidden)
        .scrollPosition($position, anchor: .center)
        .onAppear {
            if let selection {
                position.scrollTo(id: selection, anchor: .center)
            }
        }
    }

    private func cell(_ emoji: String) -> some View {
        let shape = RoundedRectangle(cornerRadius: Layout.cellCornerRadius)

        return Text(verbatim: emoji)
            .font(.elmsSans(.regular, Layout.glyph))
            .frame(maxWidth: .infinity, minHeight: Layout.cell)
            .contentShape(shape)
            .selectableSurface(isSelected: emoji == selection, in: shape)
    }
}

#Preview {
    @Previewable @State var selection = "🎨"

    EmojiGrid(
        choices: ["🎨", "📸", "✂️", "💅", "🎸", "🎓", "💪"],
        selection: selection,
        onSelect: { selection = $0 }
    )
    .padding()
    .background(Color.card)
}
