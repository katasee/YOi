import SwiftUI

struct BookingTextField: View {
    let labelKey: LocalizedStringKey
    let placeholderKey: LocalizedStringKey
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            SectionLabel(titleKey: labelKey)

            TextField(placeholderKey, text: $text, axis: axis)
                .submitLabel(axis == .horizontal ? .done : .return)
                .inputFieldStyle()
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
        axis: .vertical
    )
    .padding()
    .background(Color.background)
}
#endif
