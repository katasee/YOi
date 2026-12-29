import SwiftUI

struct IncomeCard: View {
    let monthName: String
    let income: CabinetIncome?
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: CabinetMetrics.Spacing.incomeSpacing) {
                titleRow

                amountRow

                IncomeBar(share: income?.share ?? 0)
                    .fill(Color.wine)
                    .frame(height: CabinetMetrics.Size.incomeBarHeight)
                    .background(Color.wineSoft, in: .capsule)
                    .padding(.vertical, CabinetMetrics.Spacing.incomeBarPadding)

                footnote
                    .font(.elmsSans(.medium, CabinetMetrics.Size.footnote))
                    .foregroundStyle(Color.textSecondary)
            }
            .cardSurface(
                padding: CabinetMetrics.Spacing.cardPadding,
                cornerRadius: CabinetMetrics.Size.cardCornerRadius
            )
            .contentShape(.rect(cornerRadius: CabinetMetrics.Size.cardCornerRadius))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var titleRow: some View {
        HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
            Text("cabinet.income.title \(monthName)")
                .font(.elmsSans(.medium, CabinetMetrics.Size.incomeTitle))

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.elmsSans(.semiBold, CabinetMetrics.Size.chevron))
        }
        .foregroundStyle(Color.textSecondary)
    }

    private var amountRow: some View {
        HStack(spacing: CabinetMetrics.Spacing.rowSpacing) {
            Text(verbatim: income?.amountLabel ?? " ")
                .font(.elmsSans(.bold, CabinetMetrics.Size.incomeAmount))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(CabinetMetrics.Size.incomeAmountScale)

            Spacer(minLength: 0)

            if let trend = income?.trend {
                StatsTrendLabel(trend: trend, showsPeriod: false)
                    .fixedSize()
            }
        }
    }

    private var footnote: Text {
        guard let income else { return Text(verbatim: " ") }

        if income.isEmpty {
            return Text("cabinet.income.empty")
        }

        if let expectedLabel = income.expectedLabel {
            return Text("cabinet.income.expected \(expectedLabel)")
        }

        return Text(verbatim: " ")
    }
}

#if DEBUG
#Preview {
    IncomeCard(
        monthName: CabinetPreviewData.working.monthName,
        income: CabinetPreviewData.working.income,
        onOpen: {}
    )
    .padding()
    .background(Color.background)
}
#endif
