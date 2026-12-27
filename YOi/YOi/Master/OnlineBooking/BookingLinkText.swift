import SwiftUI

struct BookingLinkText: View {
    let link: URL
    var lineLimit: Int? = 1

    var body: some View {
        Text(verbatim: (link.host() ?? "") + link.path())
            .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
            .foregroundStyle(Color.ink)
            .lineLimit(lineLimit)
            .truncationMode(.middle)
    }
}

#if DEBUG
#Preview {
    BookingLinkText(link: AppLinks.bookingPage(slug: "anna.studio"))
        .padding()
        .background(Color.background)
}
#endif
