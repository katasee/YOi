import SwiftUI

struct EmojiTile: View {
    enum Size {
        case row
        case picked

        var side: CGFloat {
            switch self {
            case .row: Layout.rowSide
            case .picked: Layout.pickedSide
            }
        }

        var cornerRadius: CGFloat {
            switch self {
            case .row: Layout.rowCornerRadius
            case .picked: Layout.pickedCornerRadius
            }
        }

        var glyph: CGFloat {
            switch self {
            case .row: Layout.rowGlyph
            case .picked: Layout.pickedGlyph
            }
        }
    }

    private enum Layout {
        static let rowSide: CGFloat = 44
        static let rowCornerRadius: CGFloat = 14
        static let rowGlyph: CGFloat = 22
        static let pickedSide: CGFloat = 56
        static let pickedCornerRadius: CGFloat = 18
        static let pickedGlyph: CGFloat = 28
    }

    let emoji: String
    var size: Size = .row

    var body: some View {
        Text(verbatim: emoji)
            .font(.elmsSans(.regular, size.glyph))
            .frame(width: size.side, height: size.side)
            .background(Color.wineSoft, in: RoundedRectangle(cornerRadius: size.cornerRadius))
    }
}

#Preview {
    HStack(spacing: 16) {
        EmojiTile(emoji: "🥊")
        EmojiTile(emoji: "🦷", size: .picked)
    }
    .padding()
    .background(Color.background)
}
