import SwiftUI

struct BookingLinkSection: View {
    @Binding var slug: String
    let problem: BookingSlug.Problem?
    let link: URL?
    let onCopy: (URL) -> Void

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

            if let link {
                BookingLinkCard(link: link, onCopy: onCopy)
            }
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var slug = "anna."

    BookingLinkSection(
        slug: $slug,
        problem: .format,
        link: AppLinks.bookingPage(slug: "anna"),
        onCopy: { _ in }
    )
    .padding()
    .background(Color.background)
}
#endif
