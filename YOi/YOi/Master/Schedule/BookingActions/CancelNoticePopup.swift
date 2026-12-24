import SwiftUI

struct CancelNoticePopup: View {
    let notice: CancelNotice
    let onDismiss: () -> Void

    var body: some View {
        PopupContainer(onDismiss: onDismiss) { dismiss in
            SchedulePopupHeader(
                title: notice.guestName,
                subtitle: String(localized: "schedule.reschedule.copied")
            )

            ClientNotifyStep(
                message: notice.message,
                contacts: notice.contacts,
                onDone: dismiss
            )
        }
    }
}

#if DEBUG
#Preview {
    if let notice = SchedulePreviewData.cancelNotice {
        Color.background
            .overlay {
                CancelNoticePopup(notice: notice, onDismiss: {})
            }
    }
}
#endif
