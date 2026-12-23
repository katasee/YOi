import CoreGraphics

enum OnlineBookingMetrics {
    enum Size {
        static let cardCornerRadius: CGFloat = 24
        static let linkCornerRadius: CGFloat = 16
        static let rowMinHeight: CGFloat = 48
        static let title: CGFloat = 15
        static let footer: CGFloat = 13
        static let networkLogo: CGFloat = 22
        static let removeIcon: CGFloat = 18
        static let warningIcon: CGFloat = 15
    }

    enum Opacity {
        static let disabled: Double = 0.4
    }

    enum Spacing {
        static let horizontalPadding: CGFloat = 16
        static let contentTopPadding: CGFloat = 16
        static let contentBottomPadding: CGFloat = 24
        static let sectionSpacing: CGFloat = 24
        static let labelSpacing: CGFloat = 8
        static let fieldSpacing: CGFloat = 16
        static let cardPadding: CGFloat = 16
        static let toggleVerticalPadding: CGFloat = 4
        static let rowSpacing: CGFloat = 10
        static let warningSpacing: CGFloat = 8
    }
}
