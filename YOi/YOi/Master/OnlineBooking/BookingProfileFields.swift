import SwiftUI

struct BookingProfileFields: View {
    @Binding var page: BookingPage
    let hasProblem: (BookingPageField) -> Bool

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.fieldSpacing) {
            BookingTextField(
                labelKey: "onlineBooking.field.name",
                placeholderKey: "onlineBooking.field.name.placeholder",
                text: $page.displayName,
                problemKey: problemKey(for: .displayName)
            )
            .id(BookingPageField.displayName)

            BookingTextField(
                labelKey: "onlineBooking.field.specialty",
                placeholderKey: "onlineBooking.field.specialty.placeholder",
                text: $page.specialty,
                problemKey: problemKey(for: .specialty)
            )
            .id(BookingPageField.specialty)

            BookingTextField(
                labelKey: "onlineBooking.field.about",
                placeholderKey: "onlineBooking.field.about.placeholder",
                text: $page.about,
                axis: .vertical,
                problemKey: problemKey(for: .about)
            )
            .id(BookingPageField.about)

            BookingTextField(
                labelKey: "onlineBooking.field.address",
                placeholderKey: "onlineBooking.field.address.placeholder",
                text: $page.address,
                problemKey: problemKey(for: .address)
            )
            .id(BookingPageField.address)
        }
    }

    private func problemKey(for field: BookingPageField) -> LocalizedStringKey? {
        hasProblem(field) ? "onlineBooking.problem.tooLong" : nil
    }
}

#if DEBUG
#Preview {
    @Previewable @State var page = OnlineBookingPreviewData.page

    BookingProfileFields(page: $page, hasProblem: { $0 == .about })
        .padding()
        .background(Color.background)
}
#endif
