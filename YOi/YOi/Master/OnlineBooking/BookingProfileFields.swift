import SwiftUI

struct BookingProfileFields: View {
    @Binding var page: BookingPage

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.fieldSpacing) {
            BookingTextField(
                labelKey: "onlineBooking.field.name",
                placeholderKey: "onlineBooking.field.name.placeholder",
                text: $page.displayName
            )

            BookingTextField(
                labelKey: "onlineBooking.field.specialty",
                placeholderKey: "onlineBooking.field.specialty.placeholder",
                text: $page.specialty
            )

            BookingTextField(
                labelKey: "onlineBooking.field.about",
                placeholderKey: "onlineBooking.field.about.placeholder",
                text: $page.about,
                axis: .vertical
            )

            BookingTextField(
                labelKey: "onlineBooking.field.address",
                placeholderKey: "onlineBooking.field.address.placeholder",
                text: $page.address
            )
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var page = OnlineBookingPreviewData.page

    BookingProfileFields(page: $page)
        .padding()
        .background(Color.background)
}
#endif
