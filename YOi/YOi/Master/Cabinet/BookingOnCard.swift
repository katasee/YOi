import SwiftUI

struct BookingOnCard: View {
    let link: URL?
    let statusText: String?
    let onOpen: () -> Void
    let onCopy: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onOpen) {
                titleRow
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

    private var titleRow: some View {
        HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
            CabinetIcon(systemImage: "link", isActive: link != nil)

            VStack(alignment: .leading, spacing: CabinetMetrics.Spacing.rowTextSpacing) {
                Text("onlineBooking.title")
                    .font(.elmsSans(.semiBold, CabinetMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)

                if let statusText {
                    Text(verbatim: statusText)
                        .font(.elmsSans(.medium, CabinetMetrics.Size.status))
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.elmsSans(.semiBold, CabinetMetrics.Size.chevron))
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.vertical, CabinetMetrics.Spacing.rowVerticalPadding)
        .frame(minHeight: CabinetMetrics.Size.rowMinHeight)
        .contentShape(.rect)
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
