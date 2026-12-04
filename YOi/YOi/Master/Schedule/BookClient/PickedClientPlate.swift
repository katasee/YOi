import SwiftUI

struct PickedClientPlate: View {
    let option: BookClientOption
    let onClear: () -> Void

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.bookRowContentSpacing) {
            ClientAvatar(initial: option.initial, size: ScheduleMetrics.Size.bookAvatar)

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.bookRowTextSpacing) {
                Text(verbatim: option.title)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowName))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)

                if let subtitle = option.subtitle {
                    Text(verbatim: subtitle)
                        .font(.elmsSans(.regular, ScheduleMetrics.Size.bookRowSubtitle))
                        .foregroundStyle(Color.wine)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            Button("common.action.clear", systemImage: "xmark", action: onClear)
                .labelStyle(.iconOnly)
                .font(.elmsSans(.bold, ScheduleMetrics.Size.bookCheck))
                .foregroundStyle(Color.textSecondary)
                .frame(width: ScheduleMetrics.Size.clearTapTarget, height: ScheduleMetrics.Size.clearTapTarget)
                .contentShape(.rect)
                .buttonStyle(.plain)
        }
        .padding(.leading, ScheduleMetrics.Spacing.bookRowPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.pickedPlateHeight)
        .background(Color.wineSoft, in: .rect(cornerRadius: ScheduleMetrics.Size.bookRowCornerRadius))
    }
}

#if DEBUG
#Preview {
    PickedClientPlate(option: SchedulePreviewData.options[0], onClear: {})
        .padding()
        .background(Color.card)
}
#endif
