import SwiftUI

struct ConflictNoticeView: View {
    let notice: ConflictNotice

    var body: some View {
        Group {
            switch notice {
            case .overlap(let entry):
                line(entry)
            case .near(let entries):
                lines(entries, title: String(localized: "schedule.conflict.nearCount \(entries.count)"))
            case .taken(let entries):
                lines(entries, title: String(localized: "schedule.regular.takenCount \(entries.count)"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, ScheduleMetrics.Spacing.conflictPadding)
        .background(notice.mark.softColor, in: .rect(cornerRadius: ScheduleMetrics.Size.conflictCornerRadius))
    }

    @ViewBuilder
    private func lines(_ entries: [ConflictEntry], title: String) -> some View {
        if entries.count > 1 {
            CollapsibleConflictList(
                title: title,
                entries: entries,
                mark: notice.mark
            )
        } else {
            ForEach(entries) { entry in
                line(entry)
            }
        }
    }

    private func line(_ entry: ConflictEntry) -> some View {
        ConflictLine(text: entry.text, mark: notice.mark)
            .padding(.vertical, ScheduleMetrics.Spacing.conflictPadding)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 12) {
        ConflictNoticeView(notice: SchedulePreviewData.overlapNotice)
        ConflictNoticeView(notice: SchedulePreviewData.nearNotice)
        ConflictNoticeView(notice: SchedulePreviewData.nearNotices)
    }
    .padding()
    .background(Color.card)
}
#endif
