import SwiftUI

struct ServicePriceField: View {
    @Binding var price: Int?

    @State private var text: String

    init(price: Binding<Int?>) {
        _price = price
        _text = State(initialValue: price.wrappedValue.map { String($0) } ?? "")
    }

    var body: some View {
        TextField(
            "setup.services.price",
            text: $text,
            prompt: Text("setup.services.price").foregroundStyle(Color.textSecondary)
        )
        .font(.elmsSans(.semiBold, SetupServicesMetrics.FontSize.name))
        .foregroundStyle(Color.ink)
        .tint(SetupPalette.rose)
        .multilineTextAlignment(.center)
        .keyboardType(.numberPad)
        .frame(width: SetupServicesMetrics.Size.priceWidth, height: SetupServicesMetrics.Size.priceHeight)
        .background(SetupPalette.choice, in: .rect(cornerRadius: SetupServicesMetrics.Size.priceCorner))
        .onChange(of: text, keepDigits)
    }

    private func keepDigits() {
        let digits = ImportedService.priceDigits(in: text)

        if digits != text {
            text = digits
        }

        price = Int(digits)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var price: Int? = 120

    ServicePriceField(price: $price)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
