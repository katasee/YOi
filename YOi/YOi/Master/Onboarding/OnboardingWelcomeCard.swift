import SwiftUI

private struct OnboardingCurrencyRow: View {
    @State private var selection: Currency

    private let onSelect: (Currency) -> Void

    init(selected: Currency, onSelect: @escaping (Currency) -> Void) {
        _selection = State(initialValue: selected)
        self.onSelect = onSelect
    }

    var body: some View {
        Menu {
            Picker(selection: $selection) {
                ForEach(Currency.allCases) { currency in
                    Text(verbatim: currency.rawValue)
                        .tag(currency)
                }
            } label: {
                EmptyView()
            }
            .pickerStyle(.inline)
        } label: {
            HStack(spacing: OnboardingMetrics.Card.spacing) {
                Text("profile.currency.title")
                    .font(.elmsSans(.regular, OnboardingMetrics.Card.title))
                    .foregroundStyle(Color.ink)

                Spacer(minLength: 0)

                Text(verbatim: selection.rawValue)
                    .font(.elmsSans(.semiBold, OnboardingMetrics.Card.title))
                    .foregroundStyle(Color.ink)

                Image(systemName: "chevron.down")
                    .font(.elmsSans(.semiBold, OnboardingMetrics.Card.chevron))
                    .foregroundStyle(Color.textSecondary)
            }
            .padding(.horizontal, OnboardingMetrics.Card.rowPadding)
            .frame(minHeight: OnboardingMetrics.Card.minTapSize)
            .raisedSurface(RoundedRectangle(cornerRadius: OnboardingMetrics.Card.rowCornerRadius))
        }
        .onChange(of: selection) {
            onSelect(selection)
        }
    }
}

struct OnboardingWelcomeCard: View {
    let currency: Currency
    let onSelectCurrency: (Currency) -> Void
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        OnboardingCenteredCard(
            systemImage: "sparkles",
            titleKey: "onboarding.welcome.title",
            messageKey: "onboarding.welcome.message"
        ) {
            VStack(alignment: .leading, spacing: OnboardingMetrics.Card.spacing) {
                Text("onboarding.welcome.currencyStep")
                    .font(.elmsSans(.semiBold, OnboardingMetrics.Card.message))
                    .foregroundStyle(Color.wine)

                OnboardingCurrencyRow(selected: currency, onSelect: onSelectCurrency)
            }
            .padding(.vertical, OnboardingMetrics.Card.spacing)

            CapsuleButton(
                titleKey: "onboarding.action.accept",
                role: .primary,
                fillsWidth: true,
                action: onAccept
            )

            CapsuleButton(
                titleKey: "onboarding.action.decline",
                role: .secondary,
                fillsWidth: true,
                action: onDecline
            )
        }
    }
}

#if DEBUG
#Preview {
    OnboardingWelcomeCard(
        currency: .pln,
        onSelectCurrency: { _ in },
        onAccept: {},
        onDecline: {}
    )
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.background)
}
#endif
