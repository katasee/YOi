import SwiftUI

enum ProfessionMetrics {
    enum FontSize {
        static let tile: CGFloat = 17
        static let row: CGFloat = 17
        static let emoji: CGFloat = 22
        static let chevron: CGFloat = 14
    }

    enum Spacing {
        static let titleTop: CGFloat = 24
        static let tilesTop: CGFloat = 20
        static let tiles: CGFloat = 10
        static let tile: CGFloat = 8
        static let listTop: CGFloat = 14
        static let row: CGFloat = 12
        static let rowHorizontal: CGFloat = 20
    }

    enum Size {
        static let tileHeight: CGFloat = 128
        static let tileCorner: CGFloat = 26
        static let picture: CGFloat = 66
        static let rowHeight: CGFloat = 54
    }

    static let columns = Array(
        repeating: GridItem(.flexible(), spacing: Spacing.tiles),
        count: 2
    )
    static let textScale: CGFloat = 0.8
}
