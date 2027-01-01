import SwiftUI

enum SetupMetrics {
    enum FontSize {
        static let title: CGFloat = 38
        static let titleTracking: CGFloat = -1.3
        static let button: CGFloat = 17
        static let arrow: CGFloat = 16
        static let back: CGFloat = 16
        static let caption: CGFloat = 13
    }

    enum Spacing {
        static let horizontalPadding: CGFloat = 20
        static let contentTop: CGFloat = 12
        static let contentBottom: CGFloat = 24
        static let footerBottom: CGFloat = 8
        static let footerTop: CGFloat = 12
        static let headerSpacing: CGFloat = 16
        static let progressSpacing: CGFloat = 6
        static let buttonSpacing: CGFloat = 10
    }

    enum Size {
        static let backButton: CGFloat = 44
        static let progressHeight: CGFloat = 4
        static let buttonHeight: CGFloat = 58
        static let outline: CGFloat = 1
    }

    static let outlineOpacity: Double = 0.07
    static let rimOpacity: Double = 0.34
    static let disabledOpacity: Double = 0.45
    static let screenFade = Animation.easeInOut(duration: 0.25)
}
