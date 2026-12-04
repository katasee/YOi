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

                    let matches = choice.matches

                    if matches.isEmpty == false {
                        GuestMatches(options: matches, onPick: choice.pick)
                    }
                } else {
                    Text("schedule.book.guest.hint")
                        .font(.elmsSans(.regular, ScheduleMetrics.Size.bookSubtitle))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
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
