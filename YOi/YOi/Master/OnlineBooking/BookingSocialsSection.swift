import SwiftUI

struct BookingSocialsSection: View {
    @Binding var socials: [BookingSocial]
    let availableNetworks: [BookingNetwork]
    let hasProblem: (BookingPageField) -> Bool
    let onAdd: (BookingNetwork) -> Void
    let onRemove: (BookingNetwork) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            SectionLabel(titleKey: "onlineBooking.section.socials")

            ForEach($socials) { $social in
                BookingSocialRow(social: $social, onRemove: onRemove)
                    .id(BookingPageField.social(social.network))

                if hasProblem(.social(social.network)) {
                    BookingFootnote(textKey: problemKey(for: social.network), color: .destructive)
                }
            }

            if availableNetworks.isEmpty == false {
                addMenu
            }

            BookingFootnote(textKey: "onlineBooking.socials.footer")
        }
        .animation(.snappy, value: availableNetworks)
    }

    private func problemKey(for network: BookingNetwork) -> LocalizedStringKey {
        network.isPhone ? "onlineBooking.problem.phone" : "onlineBooking.problem.handle"
    }

    private var addMenu: some View {
        Menu {
            ForEach(availableNetworks) { network in
                let item = BookingNetworkItem(network: network)

                Button { onAdd(network) } label: {
                    Label {
                        Text(item.titleKey)
                    } icon: {
                        Image(item.logo)
                    }
                }
            }
        } label: {
            Label("onlineBooking.action.addSocial", systemImage: "plus")
                .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                .foregroundStyle(Color.accentColor)
                .frame(minHeight: OnlineBookingMetrics.Size.rowMinHeight)
                .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
                .contentShape(.rect)
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var socials = OnlineBookingPreviewData.page.socials

    BookingSocialsSection(
        socials: $socials,
        availableNetworks: [.telegram, .facebook],
        hasProblem: { $0 == .social(.viber) },
        onAdd: { socials.append(BookingSocial(network: $0)) },
        onRemove: { network in socials.removeAll { $0.network == network } }
    )
    .padding()
    .background(Color.background)
}
#endif
