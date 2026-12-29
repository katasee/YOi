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
        static let bookingTitle: CGFloat = 17
        static let bookingMessage: CGFloat = 15
        static let rowTitle: CGFloat = 16
        static let status: CGFloat = 13
        static let rowMinHeight: CGFloat = 68
        static let linkRowMinHeight: CGFloat = 60
        static let dividerHeight: CGFloat = 1
        static let copyTitle: CGFloat = 14
        static let copyIcon: CGFloat = 13
        static let copyMinHeight: CGFloat = 44
        static let tileMinHeight: CGFloat = 124
        static let tileLineLimit = 2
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
        static let rowTextSpacing: CGFloat = 2
        static let bookingRowPadding: CGFloat = 14
        static let copySpacing: CGFloat = 7
        static let copyPadding: CGFloat = 16
        static let tilePadding: CGFloat = 14
    }
}
