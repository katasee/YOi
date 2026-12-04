import SwiftUI

struct GuestEntry: View {
    @Bindable var choice: ClientBookingChoice
    var focusesOnAppear = false

    var body: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SectionLabel(titleKey: "schedule.book.guest.label")

            if let picked = choice.pickedClient {
                PickedClientPlate(option: picked, onClear: choice.clearClient)
            } else {
                entry
            }
        }
    }

    private var entry: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SearchField(
                text: $choice.text,
                placeholderKey: "schedule.book.guest.placeholder",
                systemImage: "person",
                capitalization: .sentences,
                submitLabel: .done,
                focusesOnAppear: focusesOnAppear
            )

            if let noteText = choice.noteText {
                GuestNoteRow(text: noteText)

                if choice.matches.isEmpty == false {
                    matches
                }
            } else {
                Text("schedule.book.guest.hint")
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.bookSubtitle))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var matches: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            SectionLabel(titleKey: "schedule.book.guest.matches")

            VStack(spacing: ScheduleMetrics.Spacing.bookOptionSpacing) {
                ForEach(choice.matches) { option in
                    BookClientRow(option: option) {
                        choice.pick(option.id)
                    }
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    GuestEntry(choice: SchedulePreviewData.bookClient.choice)
        .padding()
        .background(Color.card)
}
#endif
