import CoreGraphics

enum CabinetMetrics {
    enum Size {
        static let cardCornerRadius: CGFloat = 24
        static let incomeTitle: CGFloat = 14
        static let incomeAmount: CGFloat = 32
        static let incomeAmountScale: CGFloat = 0.5
        static let incomeBarHeight: CGFloat = 8
        static let footnote: CGFloat = 13
        static let chevron: CGFloat = 13
    }

    enum Spacing {
        static let horizontalPadding: CGFloat = 16
        static let contentTopPadding: CGFloat = 16
        static let contentBottomPadding: CGFloat = 24
        static let cardSpacing: CGFloat = 12
        static let cardPadding: CGFloat = 16
        static let incomeSpacing: CGFloat = 2
        static let incomeBarPadding: CGFloat = 6
        static let rowSpacing: CGFloat = 12
    }
}
