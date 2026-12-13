import SwiftUI

struct HandleNetworkMenu: View {
    @Binding var network: ClientNetwork

    var body: some View {
        Menu {
            Picker(selection: $network) {
                ForEach(ClientNetwork.allCases) { network in
                    let item = ClientChannelItem(network: network)

                    Label {
                        Text(item.titleKey)
                    } icon: {
                        Image(item.logo)
                    }
                    .tag(network)
                }
            } label: {
                EmptyView()
            }
        } label: {
            HStack(spacing: ClientsMetrics.Spacing.countryMenuSpacing) {
                Image(ClientChannelItem(network: network).logo)
                    .resizable()
                    .frame(width: ClientsMetrics.Size.channelLogo, height: ClientsMetrics.Size.channelLogo)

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
