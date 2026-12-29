import SwiftUI

struct BookingOnCard: View {
    let link: URL?
    let statusText: String?
    let onOpen: () -> Void
    let onCopy: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onOpen) {
                CabinetRowLabel(
                    titleKey: "onlineBooking.title",
                    systemImage: "link",
                    statusText: statusText,
                    isActive: link != nil
                )
            }
            .buttonStyle(.plain)

            if let link {
                Color.hairline
                    .frame(height: CabinetMetrics.Size.dividerHeight)

                HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
                    BookingLinkText(link: link)

                    Spacer(minLength: 0)

                    CopyLinkButton(action: onCopy)
                }
                .frame(minHeight: CabinetMetrics.Size.linkRowMinHeight)
            }
        }
        .padding(.horizontal, CabinetMetrics.Spacing.bookingRowPadding)
        .cardSurface(padding: 0, cornerRadius: CabinetMetrics.Size.cardCornerRadius)
    }
}

#if DEBUG
#Preview {
    BookingOnCard(
        link: AppLinks.bookingPage(slug: "olena"),
        statusText: "3 нові записи за тиждень",
        onOpen: {},
        onCopy: {}
    )
    .padding()
    .background(Color.background)
}
#endif
