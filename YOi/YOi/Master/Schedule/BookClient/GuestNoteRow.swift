import SwiftUI

struct GuestNoteRow: View {
    let text: String

    var body: some View {
        HStack(spacing: ScheduleMetrics.Spacing.bookRowContentSpacing) {
            Image(systemName: "pencil")
                .font(.elmsSans(.semiBold, ScheduleMetrics.Size.bookCheck))
                .foregroundStyle(Color.wine)
                .frame(width: ScheduleMetrics.Size.bookAvatar, height: ScheduleMetrics.Size.bookAvatar)
                .raisedSurface(Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: ScheduleMetrics.Spacing.bookRowTextSpacing) {
                Text(verbatim: text)
                    .font(.elmsSans(.semiBold, ScheduleMetrics.Size.rowName))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)

                Text("schedule.book.guest.asText")
                    .font(.elmsSans(.regular, ScheduleMetrics.Size.bookRowSubtitle))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Image(systemName: "checkmark")
                .font(.elmsSans(.bold, ScheduleMetrics.Size.bookCheck))
                .foregroundStyle(Color.wine)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, ScheduleMetrics.Spacing.bookRowPadding)
        .frame(maxWidth: .infinity, minHeight: ScheduleMetrics.Size.bookRowHeight)
        .background(Color.wineSoft, in: .rect(cornerRadius: ScheduleMetrics.Size.bookRowCornerRadius))
    }
}

#if DEBUG
#Preview {
    GuestNoteRow(text: "Аня манік")
        .padding()
        .background(Color.card)
}
#endif
