import SwiftUI

struct MessengerChips: View {
    let offered: [ClientMessenger]
    let selected: Set<ClientMessenger>
    let onToggle: (ClientMessenger) -> Void

    var body: some View {
        if offered.isEmpty == false {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: ClientsMetrics.Spacing.messengerChipSpacing) {
                    label
                    chips
                }

                VStack(alignment: .leading, spacing: ClientsMetrics.Spacing.messengerLabelSpacing) {
                    label
                    chips
                }
            }
            .glassEffectGroup()
        }
    }

    private var label: some View {
        Text("clients.form.messengers.label")
            .font(.elmsSans(.regular, ClientsMetrics.Size.messengerLabel))
            .foregroundStyle(Color.textSecondary)
            .fixedSize()
    }

    private var chips: some View {
        HStack(spacing: ClientsMetrics.Spacing.messengerChipSpacing) {
            ForEach(offered) { messenger in
                chip(messenger)
            }
        }
    }

    private func chip(_ messenger: ClientMessenger) -> some View {
        let item = ClientChannelItem(messenger: messenger)
        let isSelected = selected.contains(messenger)

        return Button {
            onToggle(messenger)
        } label: {
            Label {
                Text(item.titleKey)
            } icon: {
                Image(item.logo)
                    .resizable()
                    .frame(width: ClientsMetrics.Size.channelLogo, height: ClientsMetrics.Size.channelLogo)
            }
            .font(.elmsSans(.medium, ClientsMetrics.Size.messengerChip))
            .foregroundStyle(isSelected ? Color.onPrimary : Color.ink)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, ClientsMetrics.Spacing.messengerChipPadding)
            .frame(minHeight: ClientsMetrics.Size.messengerChipHeight)
            .selectableSurface(isSelected: isSelected, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var selected: Set<ClientMessenger> = [.viber]

    MessengerChips(
        offered: ClientMessenger.allCases,
        selected: selected,
        onToggle: { messenger in
            if selected.remove(messenger) == nil {
                selected.insert(messenger)
            }
        }
    )
    .padding()
    .background(Color.background)
}
#endif
