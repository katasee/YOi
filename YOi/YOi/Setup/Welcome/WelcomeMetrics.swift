import SwiftUI

enum WelcomeMetrics {
    enum Phone {
        static let width: CGFloat = 322
        static let height: CGFloat = 640
        static let bezel: CGFloat = 5
        static let cornerRadius: CGFloat = 50
        static let screenCornerRadius: CGFloat = 45
        static let scale: CGFloat = 0.794
        static let screenWidth: CGFloat = 393
        static let fadeStart: Double = 0.66
        static let fadeEnd: Double = 0.98
    }

    enum Glow {
        static let opacity: Double = 0.12
        static let radius: CGFloat = 0.73
        static let rim = LinearGradient(
            stops: [
                .init(color: .white.opacity(0.19), location: 0),
                .init(color: .white.opacity(SetupMetrics.outlineOpacity), location: 0.15)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    enum Spacing {
        static let titleTop: CGFloat = 12
        static let buttonsTop: CGFloat = 22
        static let buttons: CGFloat = 12
        static let consentTop: CGFloat = 6
        static let emailIcon: CGFloat = 9
        static let benefitsTitleTop: CGFloat = 14
        static let benefitsTop: CGFloat = 24
        static let cards: CGFloat = 10
        static let cardPadding: CGFloat = 18
        static let cardContent: CGFloat = 8
        static let banner: CGFloat = 12
        static let monthCells: CGFloat = 4
        static let bars: CGFloat = 6
        static let barsTop: CGFloat = 8
        static let avatarOverlap: CGFloat = -7
    }

    enum Size {
        static let wideCardHeight: CGFloat = 150
        static let squareCardHeight: CGFloat = 212
        static let clientsCardHeight: CGFloat = 130
        static let cardCornerRadius: CGFloat = 28
        static let bannerHeight: CGFloat = 64
        static let bannerCornerRadius: CGFloat = 20
        static let bannerIcon: CGFloat = 40
        static let bannerIconCornerRadius: CGFloat = 12
        static let monthCell: CGFloat = 15
        static let monthCellCornerRadius: CGFloat = 5
        static let barsHeight: CGFloat = 52
        static let barCornerRadius: CGFloat = 6
        static let avatar: CGFloat = 48
        static let avatarOutline: CGFloat = 2.5
    }

    enum FontSize {
        static let cardTitle: CGFloat = 17
        static let bannerTitle: CGFloat = 15
        static let bannerText: CGFloat = 14
        static let income: CGFloat = 25
        static let initial: CGFloat = 18
        static let email: CGFloat = 16
    }

    enum AnimationStyle {
        static let dropOffset: CGFloat = -24
        static let dropScale: CGFloat = 0.95
        static let popScale: CGFloat = 0.3
        static let drop = curve(0.7).delay(0.4)

        static func pop(_ index: Int) -> Animation {
            curve(0.35).delay(0.5 + 0.025 * Double(index))
        }

        private static func curve(_ duration: Double) -> Animation {
            .timingCurve(0.2, 0.8, 0.2, 1, duration: duration)
        }
    }
}
