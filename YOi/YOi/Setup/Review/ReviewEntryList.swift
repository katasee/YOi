import SwiftUI

struct ReviewEntryList: View {
    let titleKey: LocalizedStringKey
    let hintKey: LocalizedStringKey
    let entries: [ImportedEntry]
    let currency: Currency
    var onToggle: ((ImportedEntry) -> Void)?
    let onEdit: (ImportedEntry) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ReviewMetrics.Spacing.sectionBottom) {
            HStack(alignment: .firstTextBaseline, spacing: ReviewMetrics.Spacing.section) {
                Text(titleKey)
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.section))
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(hintKey)
                    .font(.elmsSans(.regular, ReviewMetrics.FontSize.hint))
                    .foregroundStyle(SetupPalette.note)
                    .layoutPriority(1)
            }
            .lineLimit(1)
            .minimumScaleFactor(ReviewMetrics.textScale)

            LazyVStack(spacing: 0) {
                ForEach(entries) { entry in
                    Color.hairline
                        .frame(height: SetupMetrics.Size.outline)

                    row(entry)
                }
            }
        }
        .padding(.top, ReviewMetrics.Spacing.sectionTop)
    }

    private func row(_ entry: ImportedEntry) -> some View {
        HStack(spacing: 0) {
            if let onToggle {
                Button {
                    onToggle(entry)
                } label: {
                    ReviewTick(isOn: entry.isIncluded)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("setup.review.include \(entry.summary)"))
            }

            ReviewEntryRow(entry: entry, currency: currency, onEdit: { onEdit(entry) })
        }
    }
}

#if DEBUG
#Preview {
    ReviewEntryList(
        titleKey: "setup.review.personal",
        hintKey: "setup.review.personal.hint",
        entries: ReviewPreviewData.entries(),
        currency: .pln,
        onToggle: { _ in },
        onEdit: { _ in }
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
