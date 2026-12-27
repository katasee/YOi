import SwiftUI

struct BookingAddressField: View {
    @Binding var slug: String
    let problem: BookingSlug.Problem?
    let isFree: Bool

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

            footnote
        }
    }

    private var footnote: BookingFootnote {
        switch problem {
        case .unavailable:
            BookingFootnote(textKey: "onlineBooking.link.unavailable", color: .destructive)
        case .format:
            BookingFootnote(textKey: "onlineBooking.link.hint", color: .destructive)
        case nil where isFree:
            BookingFootnote(textKey: "onlineBooking.link.free", color: .statusConfirmed)
        case nil:
            BookingFootnote(textKey: "onlineBooking.link.hint")
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var slug = "anna"

    BookingAddressField(slug: $slug, problem: nil, isFree: true)
        .padding()
        .background(Color.background)
}
#endif
