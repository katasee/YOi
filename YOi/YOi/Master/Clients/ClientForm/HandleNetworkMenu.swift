import SwiftUI

struct HandleNetworkMenu: View {
    @Binding var network: ClientNetwork

    var body: some View {
        Menu {
            Picker(selection: $network) {
                ForEach(ClientNetwork.allCases) { network in
                    let item = ClientChannelItem(network: network)

                    Label(item.titleKey, systemImage: item.systemImage)
                        .tag(network)
                }
            } label: {
                EmptyView()
            }
        } label: {
            HStack(spacing: ClientsMetrics.Spacing.countryMenuSpacing) {
                Image(systemName: ClientChannelItem(network: network).systemImage)
                    .foregroundStyle(Color.ink)

                Image(systemName: "chevron.down")
                    .font(.elmsSans(.semiBold, ClientsMetrics.Size.countryChevron))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var network = ClientNetwork.telegram

    HandleNetworkMenu(network: $network)
        .inputFieldStyle()
        .padding()
        .background(Color.background)
}
#endif
