import SwiftUI

enum BookingActionRole {
    case regular
    case destructive
}

struct BookingActionLabel: View {
    let titleKey: LocalizedStringKey
    let icon: IconSource
    var role = BookingActionRole.regular
    var isChecked = false

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.actionContentSpacing) {
            leadingIcon

            Text(titleKey)
                .font(.elmsSans(.semiBold, ScheduleMetrics.Size.actionTitle))
                .foregroundStyle(role == .destructive ? Color.destructive : Color.ink)

            Spacer(minLength: 0)

            if isChecked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.elmsSans(.medium, ScheduleMetrics.Size.actionIcon))
                    .foregroundStyle(Color.freeSlot)
            }
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.actionRowPadding)
        .frame(minHeight: ScheduleMetrics.Size.actionRowHeight)
        .cardSurface(padding: 0, cornerRadius: ScheduleMetrics.Size.actionRowCornerRadius)
        .contentShape(.rect(cornerRadius: ScheduleMetrics.Size.actionRowCornerRadius))
    }

    @ViewBuilder
    private var leadingIcon: some View {
        switch icon {
        case .symbol(let name) where role == .destructive:
            Image(systemName: name)
                .font(.elmsSans(.medium, ScheduleMetrics.Size.actionIcon))
                .foregroundStyle(Color.destructive)
                .frame(width: ScheduleMetrics.Size.actionIconColumn)
                .accessibilityHidden(true)
        case .symbol(let name):
            IconBadge(systemName: name)
        case .asset(let resource):
            Image(resource)
                .resizable()
                .frame(width: ScheduleMetrics.Size.actionLogo, height: ScheduleMetrics.Size.actionLogo)
                .frame(width: ScheduleMetrics.Size.actionIconColumn)
                .accessibilityHidden(true)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: ScheduleMetrics.Spacing.actionSpacing) {
        BookingActionLabel(titleKey: "schedule.actions.write", icon: .symbol("bubble.left"))
        BookingActionLabel(
            titleKey: "clients.contact.whatsapp",
            icon: .asset(.whatsAppLogo),
            isChecked: true
        )
        BookingActionLabel(
            titleKey: "schedule.actions.cancelBooking",
            icon: .symbol("xmark.circle"),
            role: .destructive
        )
    }
    .padding()
    .background(Color.card)
}
#endif
