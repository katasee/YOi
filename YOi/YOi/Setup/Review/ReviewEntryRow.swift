import SwiftUI

struct ReviewEntryRow: View {
    let entry: ImportedEntry
    let currency: Currency
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: ReviewMetrics.Spacing.rowItems) {
                column(entry.dayText, width: ReviewMetrics.Size.rowDay)
                    .font(.elmsSans(.regular, ReviewMetrics.FontSize.rowDay))
                    .foregroundStyle(entry.date == nil ? SetupPalette.peach : SetupPalette.note)

                column(entry.timeText, width: ReviewMetrics.Size.rowTime)
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.row))
                    .foregroundStyle(isTimeInDoubt ? SetupPalette.peach : Color.ink)

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: ReviewMetrics.Spacing.rowText) {
                        Text(verbatim: entry.name ?? "?")
                            .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.row))
                            .layoutPriority(1)

                        if let service = entry.service {
                            Text(verbatim: service)
                                .font(.elmsSans(.regular, ReviewMetrics.FontSize.row))
                                .foregroundStyle(SetupPalette.note)
                        }
                    }
                    .lineLimit(1)

                    if isTimeInDoubt, entry.time != nil {
                        Text("setup.review.checkTime")
                            .font(.elmsSans(.medium, ReviewMetrics.FontSize.doubt))
                            .foregroundStyle(SetupPalette.peach)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let price = entry.price {
                    Text(ServiceFormat.price(price, currency: currency))
                        .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.row))
                        .lineLimit(1)
                        .layoutPriority(1)
                }

                Image(systemName: "pencil")
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.pencil))
                    .foregroundStyle(Color.wine)
            }
            .foregroundStyle(Color.ink)
            .padding(.vertical, ReviewMetrics.Spacing.rowVertical)
            .frame(minHeight: ReviewMetrics.Size.rowHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var isTimeInDoubt: Bool {
        entry.time == nil || entry.doubts.contains(.time)
    }

    private func column(_ text: String?, width: CGFloat) -> some View {
        Text(verbatim: text ?? "?")
            .lineLimit(1)
            .minimumScaleFactor(ReviewMetrics.textScale)
            .frame(width: width, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        ForEach(ReviewPreviewData.entries()) { entry in
            ReviewEntryRow(entry: entry, currency: .pln, onEdit: {})
        }
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
