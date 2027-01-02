import SwiftUI

enum SetupServicesMetrics {
    enum FontSize {
        static let subtitle: CGFloat = 16
        static let currency: CGFloat = 16
        static let name: CGFloat = 17
        static let sign: CGFloat = 15
        static let tick: CGFloat = 12
        static let add: CGFloat = 16
    }

    enum Spacing {
        static let titleTop: CGFloat = 24
        static let subtitleTop: CGFloat = 6
        static let currencyTop: CGFloat = 18
        static let currencyInset: CGFloat = 3
        static let listTop: CGFloat = 14
        static let rows: CGFloat = 8
        static let row: CGFloat = 8
        static let rowLeading: CGFloat = 20
        static let tickLeading: CGFloat = 14
        static let rowTrailing: CGFloat = 16
        static let rowVertical: CGFloat = 8
        static let tick: CGFloat = 10
    }

    enum Size {
        static let currencyHeight: CGFloat = 44
        static let rowHeight: CGFloat = 60
        static let corner: CGFloat = 22
        static let priceWidth: CGFloat = 72
        static let priceHeight: CGFloat = 44
        static let priceCorner: CGFloat = 14
        static let signWidth: CGFloat = 36
        static let tick: CGFloat = 26
        static let outline: CGFloat = 1.5
        static let addHeight: CGFloat = 54
    }

    static let dash: [CGFloat] = [5, 4]
    static let nameLines = 2
    static let titleScale: CGFloat = 0.8
    static let change = Animation.easeOut(duration: 0.2)
}
