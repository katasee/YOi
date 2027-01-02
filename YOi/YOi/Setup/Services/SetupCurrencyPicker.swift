import SwiftUI

struct SetupCurrencyPicker: View {
    @Binding var selection: Currency

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Currency.allCases) { currency in
                Button {
                    selection = currency
                } label: {
                    Text(verbatim: currency.rawValue)
                        .font(.elmsSans(.semiBold, SetupServicesMetrics.FontSize.currency))
                        .foregroundStyle(currency == selection ? Color.onPrimary : SetupPalette.note)
                        .frame(maxWidth: .infinity, minHeight: SetupServicesMetrics.Size.currencyHeight)
                        .background(currency == selection ? Color.primaryFill : .clear, in: .capsule)
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(SetupServicesMetrics.Spacing.currencyInset)
        .background {
            Capsule()
                .fill(Color.card)
                .strokeBorder(
                    .white.opacity(SetupMetrics.outlineOpacity),
                    lineWidth: SetupMetrics.Size.outline
                )
        }
        .animation(SetupServicesMetrics.change, value: selection)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var currency = Currency.pln

    SetupCurrencyPicker(selection: $currency)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
