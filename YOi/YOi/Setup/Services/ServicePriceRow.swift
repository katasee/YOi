import SwiftUI

struct ServicePriceRow: View {
    @Binding var service: ImportedService

    let currency: Currency
    let hasTick: Bool
    let startsEditing: Bool

    @FocusState private var isNaming: Bool

    var body: some View {
        HStack(spacing: SetupServicesMetrics.Spacing.row) {
            name
                .font(.elmsSans(.semiBold, SetupServicesMetrics.FontSize.name))
                .frame(maxWidth: .infinity, alignment: .leading)

            if service.isKept {
                ServicePriceField(price: $service.price)

                Text(verbatim: currency.rawValue)
                    .font(.elmsSans(.regular, SetupServicesMetrics.FontSize.sign))
                    .foregroundStyle(SetupPalette.note)
                    .frame(width: SetupServicesMetrics.Size.signWidth, alignment: .leading)
            }
        }
        .padding(.leading, isTickable ? SetupServicesMetrics.Spacing.tickLeading : SetupServicesMetrics.Spacing.rowLeading)
        .padding(.trailing, SetupServicesMetrics.Spacing.rowTrailing)
        .padding(.vertical, SetupServicesMetrics.Spacing.rowVertical)
        .frame(minHeight: SetupServicesMetrics.Size.rowHeight)
        .importCard(cornerRadius: SetupServicesMetrics.Size.corner)
        .onAppear {
            isNaming = startsEditing
        }
    }

    private var isTickable: Bool {
        hasTick && service.isAdded == false
    }

    @ViewBuilder
    private var name: some View {
        if service.isAdded {
            TextField(
                "setup.services.name",
                text: $service.name,
                prompt: Text("setup.services.name").foregroundStyle(Color.textSecondary)
            )
            .focused($isNaming)
            .submitLabel(.done)
            .foregroundStyle(Color.ink)
            .tint(SetupPalette.rose)
            .frame(minHeight: SetupServicesMetrics.Size.priceHeight)
        } else if isTickable {
            Button(action: toggle) {
                HStack(spacing: SetupServicesMetrics.Spacing.tick) {
                    ServiceTick(isOn: service.isKept)

                    title
                }
                .frame(
                    maxWidth: .infinity,
                    minHeight: SetupServicesMetrics.Size.priceHeight,
                    alignment: .leading
                )
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        } else {
            title
        }
    }

    private var title: some View {
        Text(verbatim: service.name)
            .foregroundStyle(service.isKept ? Color.ink : SetupPalette.note)
            .lineLimit(SetupServicesMetrics.nameLines)
            .multilineTextAlignment(.leading)
    }

    private func toggle() {
        withAnimation(SetupServicesMetrics.change) {
            service.isKept.toggle()
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var service = ImportedService(name: "Манікюр з гель-лаком", price: 150)

    ServicePriceRow(
        service: $service,
        currency: .pln,
        hasTick: true,
        startsEditing: false
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
