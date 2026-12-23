import CoreGraphics

enum ServicesMetrics {
    enum Size {
        static let rowCornerRadius: CGFloat = 24
        static let rowIcon: CGFloat = 36
        static let rowIconGlyph: CGFloat = 15
        static let rowEmoji: CGFloat = 22
        static let addButton: CGFloat = 52
        static let addIcon: CGFloat = 20
        static let handleGlyph: CGFloat = 17
        static let handleWidth: CGFloat = 32
        static let handleHeight: CGFloat = 44
        static let liftScale: CGFloat = 1.03
        static let autoScrollZone: CGFloat = 60
        static let autoScrollMaxStep: CGFloat = 12
    }

    enum Opacity {
        static let stoppedEmoji = 0.4
    }

    enum Spacing {
        static let horizontalPadding: CGFloat = 16
        static let introTopPadding: CGFloat = 8
        static let sectionTopPadding: CGFloat = 24
        static let listTopPadding: CGFloat = 12
        static let listBottomPadding: CGFloat = 24
        static let rowSpacing: CGFloat = 12
        static let rowContentSpacing: CGFloat = 12
        static let rowHorizontalPadding: CGFloat = 14
        static let rowVerticalPadding: CGFloat = 14
    }
}
