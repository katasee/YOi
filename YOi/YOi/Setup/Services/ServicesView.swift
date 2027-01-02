import SwiftUI

struct ServicesView: View {
    @Bindable var model: ServicesViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    @State private var addedId: UUID?

    var body: some View {
        SetupScreenLayout(glow: .services) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.services.progress, onBack: onBack)

                Text("setup.services.title")
                    .font(.elmsSans(.semiBold, SetupMetrics.FontSize.title))
                    .tracking(SetupMetrics.FontSize.titleTracking)
                    .lineLimit(1)
                    .minimumScaleFactor(SetupServicesMetrics.titleScale)
                    .foregroundStyle(Color.ink)
                    .padding(.top, SetupServicesMetrics.Spacing.titleTop)

                Text(subtitleKey)
                    .font(.elmsSans(.regular, SetupServicesMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, SetupServicesMetrics.Spacing.subtitleTop)

                SetupCurrencyPicker(selection: $model.currency)
                    .padding(.top, SetupServicesMetrics.Spacing.currencyTop)

                list
                    .padding(.top, SetupServicesMetrics.Spacing.listTop)
            }
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                isEnabled: model.canContinue,
                action: onContinue
            )
        }
    }

    private var subtitleKey: LocalizedStringKey {
        switch model.source {
        case .bookings: "setup.services.subtitle.bookings"
        case .profession: "setup.services.subtitle.profession"
        case .own: "setup.services.subtitle.own"
        }
    }

    private var list: some View {
        VStack(spacing: SetupServicesMetrics.Spacing.rows) {
            ForEach($model.services) { $service in
                ServicePriceRow(
                    service: $service,
                    currency: model.currency,
                    hasTick: model.source == .profession,
                    startsEditing: service.id == addedId
                )
            }

            if model.canAdd {
                AddServiceButton(action: add)
            }
        }
    }

    private func add() {
        addedId = model.addEmpty()
    }
}

#if DEBUG
#Preview {
    ServicesView(
        model: ServicesViewModel(
            professions: Array(SetupPreviewData.professions.prefix(1)),
            addsOwn: false,
            currency: .pln
        ),
        onBack: {},
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
