import SwiftUI

struct CabinetRowLabel: View {
    let titleKey: LocalizedStringKey
    let systemImage: String
    let statusText: String?
    let isActive: Bool

    var body: some View {
        HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
            CabinetIcon(systemImage: systemImage, isActive: isActive)

            VStack(alignment: .leading, spacing: CabinetMetrics.Spacing.rowTextSpacing) {
                Text(titleKey)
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
    CabinetRowLabel(
        titleKey: "onlineBooking.title",
        systemImage: "link",
        statusText: "3 нові записи за тиждень",
        isActive: true
    )
    .padding()
    .background(Color.background)
}
#endif
