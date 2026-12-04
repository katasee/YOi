import SwiftUI

struct GuestMatches: View {
    let options: [BookClientOption]
    let onPick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SectionLabel(titleKey: "schedule.book.guest.matches")

            VStack(spacing: ScheduleMetrics.Spacing.bookOptionSpacing) {
                ForEach(options) { option in
                    BookClientRow(option: option) {
                        onPick(option.id)
                    }
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    GuestMatches(options: SchedulePreviewData.options, onPick: { _ in })
        .padding()
        .background(Color.card)
}
#endif
