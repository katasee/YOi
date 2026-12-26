import SwiftUI

struct BookingTextField: View {
    let labelKey: LocalizedStringKey
    let placeholderKey: LocalizedStringKey
    @Binding var text: String
    var axis: Axis = .horizontal
    var problemKey: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            SectionLabel(titleKey: labelKey)

            TextField(placeholderKey, text: $text, axis: axis)
                .submitLabel(axis == .horizontal ? .done : .return)
                .inputFieldStyle()

            if let problemKey {
                BookingFootnote(textKey: problemKey, color: .destructive)
            }
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var text = ""

    BookingTextField(
        labelKey: "onlineBooking.field.about",
        placeholderKey: "onlineBooking.field.about.placeholder",
        text: $text,
        axis: .vertical,
        problemKey: "onlineBooking.problem.tooLong"
    )
    .padding()
    .background(Color.background)
}
#endif
