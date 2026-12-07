import Foundation

struct AddedNotice: Equatable {
    enum Kind {
        case windows
        case plans
        case booking
        case bookings
    }

    enum Outcome: Equatable {
        case saved(dates: [String])
        case failed
        case windowsKept
        case plansUncut
    }

    let kind: Kind
    let outcome: Outcome

    var isSaved: Bool {
        if case .saved = outcome { true } else { false }
    }

    var dayId: String? {
        guard case .saved(let dates) = outcome, Set(dates).count == 1 else { return nil }

        return dates.first
    }

    var toast: ToastMessage {
        switch outcome {
        case .saved(let dates): ToastMessage(text: savedText(dates.count), style: .success)
        case .failed: ToastMessage(text: failedText, style: .failure)
        case .windowsKept: ToastMessage(text: String(localized: "schedule.replace.windowsKept"), style: .failure)
        case .plansUncut: ToastMessage(text: String(localized: "schedule.replace.plansUncut"), style: .failure)
        }
    }

    private func savedText(_ count: Int) -> String {
        switch kind {
        case .windows: String(localized: "schedule.added.windows \(count)")
        case .plans: String(localized: "schedule.added.plans \(count)")
        case .booking: String(localized: "schedule.added.booking")
        case .bookings: String(localized: "schedule.added.bookings \(count)")
        }
    }

    private var failedText: String {
        switch kind {
        case .windows: String(localized: "schedule.added.windowsFailed")
        case .plans: String(localized: "schedule.added.plansFailed")
        case .booking, .bookings: String(localized: "schedule.added.bookingFailed")
        }
    }
}
