import SwiftUI

struct BookingAddressField: View {
    @Binding var slug: String
    let problem: BookingSlug.Problem?

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            SectionLabel(titleKey: "onlineBooking.section.link")

            HStack(spacing: 0) {
                Text(verbatim: "getyoi.app/book/")
                    .foregroundStyle(Color.textSecondary)

                TextField("onlineBooking.link.placeholder", text: $slug)
                    .keyboardType(.asciiCapable)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
            }
            .inputFieldStyle()

            BookingFootnote(
                textKey: problem == .unavailable ? "onlineBooking.link.unavailable" : "onlineBooking.link.hint",
                color: problem == nil ? .textSecondary : .destructive
            )
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var slug = "anna."

    BookingAddressField(slug: $slug, problem: .format)
        .padding()
        .background(Color.background)
}
#endif
