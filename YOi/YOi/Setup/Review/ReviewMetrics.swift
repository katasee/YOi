import SwiftUI

enum ReviewMetrics {
    enum FontSize {
        static let profession: CGFloat = 18
        static let question: CGFloat = 17
        static let hint: CGFloat = 14
        static let choice: CGFloat = 15
        static let section: CGFloat = 16
        static let row: CGFloat = 16
        static let rowDay: CGFloat = 15
        static let doubt: CGFloat = 12
        static let pencil: CGFloat = 14
        static let tick: CGFloat = 22
        static let formTitle: CGFloat = 24
        static let formLabel: CGFloat = 16
        static let formValue: CGFloat = 17
    }

    enum Spacing {
        static let titleTop: CGFloat = 24
        static let titleBottom: CGFloat = 18
        static let cards: CGFloat = 12
        static let card: CGFloat = 12
        static let cardHorizontal: CGFloat = 18
        static let cardVertical: CGFloat = 14
        static let professionLeading: CGFloat = 14
        static let professionTrailing: CGFloat = 14
        static let profession: CGFloat = 10
        static let questionText: CGFloat = 4
        static let choices: CGFloat = 8
        static let choiceHorizontal: CGFloat = 15
        static let sectionTop: CGFloat = 20
        static let sectionBottom: CGFloat = 8
        static let section: CGFloat = 8
        static let rowText: CGFloat = 5
        static let addTop: CGFloat = 12
        static let rowItems: CGFloat = 8
        static let rowVertical: CGFloat = 6
        static let form: CGFloat = 10
        static let formField: CGFloat = 18
        static let days: CGFloat = 4
    }

    enum Size {
        static let card: CGFloat = 28
        static let ring: CGFloat = 1.5
        static let choiceHeight: CGFloat = 44
        static let rowHeight: CGFloat = 46
        static let rowDay: CGFloat = 66
        static let rowTime: CGFloat = 60
        static let tick: CGFloat = 44
        static let formField: CGFloat = 54
        static let formFieldCorner: CGFloat = 20
    }

    static let textScale: CGFloat = 0.7
    static let change = Animation.easeOut(duration: 0.25)
}
