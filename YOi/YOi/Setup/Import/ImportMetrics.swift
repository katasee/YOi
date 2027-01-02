import SwiftUI

enum ImportMetrics {
    enum FontSize {
        static let subtitle: CGFloat = 16
        static let section: CGFloat = 16
        static let source: CGFloat = 16
        static let cardTitle: CGFloat = 20
        static let cardSubtitle: CGFloat = 15
        static let cardIcon: CGFloat = 24
        static let chevron: CGFloat = 14
        static let note: CGFloat = 14
        static let link: CGFloat = 16
        static let editor: CGFloat = 17
        static let count: CGFloat = 104
        static let countTracking: CGFloat = -4
        static let readingTitle: CGFloat = 26
        static let readingTracking: CGFloat = -0.6
        static let remove: CGFloat = 12
        static let consentTitle: CGFloat = 20
        static let consentText: CGFloat = 15
    }

    enum Spacing {
        static let titleTop: CGFloat = 36
        static let compactTitleTop: CGFloat = 20
        static let subtitleTop: CGFloat = 6
        static let sectionTop: CGFloat = 30
        static let sectionBottom: CGFloat = 12
        static let sources: CGFloat = 10
        static let sourceIcon: CGFloat = 9
        static let cards: CGFloat = 12
        static let cardIcon: CGFloat = 18
        static let cardText: CGFloat = 3
        static let cardPadding: CGFloat = 20
        static let noteTop: CGFloat = 14
        static let noteInset: CGFloat = 4
        static let editorTop: CGFloat = 18
        static let editorPadding: CGFloat = 15
        static let placeholderLeading: CGFloat = 5
        static let placeholderTop: CGFloat = 8
        static let editorLine: CGFloat = 4
        static let pages: CGFloat = 12
        static let removeInset: CGFloat = 2
        static let readingInset: CGFloat = 22
        static let readingTop: CGFloat = 28
        static let readingText: CGFloat = 12
        static let count: CGFloat = 14
        static let countBottom: CGFloat = 8
        static let scanOverhang: CGFloat = 14
        static let linkTop: CGFloat = 16
        static let listVertical: CGFloat = 6
        static let consentRows: CGFloat = 10
        static let consentIcon: CGFloat = 12
    }

    enum Size {
        static let sourceHeight: CGFloat = 60
        static let sourceCorner: CGFloat = 24
        static let sourceIcon: CGFloat = 20
        static let cardHeight: CGFloat = 92
        static let cardCorner: CGFloat = 28
        static let cardIconWidth: CGFloat = 30
        static let ring: CGFloat = 1.5
        static let linkHeight: CGFloat = 44
        static let editorCorner: CGFloat = 26
        static let pageAspect: CGFloat = 0.72
        static let pageCorner: CGFloat = 16
        static let remove: CGFloat = 28
        static let removeTap: CGFloat = 44
        static let readingCorner: CGFloat = 14
        static let scanHeight: CGFloat = 3
        static let readingFade: CGFloat = 130
        static let statusHeight: CGFloat = 136
        static let consentIconWidth: CGFloat = 22
    }

    static let pageColumns = Array(
        repeating: GridItem(.flexible(), spacing: Spacing.pages),
        count: 3
    )
    static let titleScale: CGFloat = 0.8
    static let pageTilt = Angle.degrees(-2)
    static let scan = Animation.easeInOut(duration: 2.4).repeatForever(autoreverses: true)
    static let scanStart: CGFloat = 0.04
    static let scanEnd: CGFloat = 0.9
    static let countChange = Animation.easeOut(duration: 0.3)
}
