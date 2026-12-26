import Foundation
import Testing
@testable import YOi

struct RefusalNoticeTests {
    @Test func namesTheWindowThatWasNotDeleted() {
        let notice = RefusalNotice([change("2026-12-24", .delete)])

        #expect(notice.title == String(localized: "refusal.delete.title"))
        #expect(notice.message == String(localized: "refusal.delete.message \(when("2026-12-24", "14:00"))"))
    }

    @Test func namesBothTimesOfAMove() {
        let old = ShownWindow(Slot(date: "2026-12-24", time: "10:00"))
        let notice = RefusalNotice([change("2026-12-25", .move(from: old))])

        #expect(notice.message.contains(when("2026-12-25", "14:00")))
        #expect(notice.message.contains(when("2026-12-24", "10:00")))
    }

    @Test func listsSeveralWindowsByDate() {
        let notice = RefusalNotice([change("2026-12-27", .book), change("2026-12-24", .delete)])
        let rows = [
            String(localized: "refusal.list.delete \(when("2026-12-24", "14:00"))"),
            String(localized: "refusal.list.book \(when("2026-12-27", "14:00"))")
        ]

        #expect(notice.title == String(localized: "refusal.list.title"))
        #expect(notice.message.contains(rows.joined(separator: "\n")))
    }

    @Test(arguments: [(5, nil), (6, 1), (9, 4)] as [(Int, Int?)])
    func cutsALongList(count: Int, hidden: Int?) {
        let changes = (1...count).map { change("2026-12-0\($0)", .book) }
        let notice = RefusalNotice(changes)

        #expect(notice.message.contains(when("2026-12-05", "14:00")))
        #expect(notice.message.contains(when("2026-12-06", "14:00")) == false)

        if let hidden {
            #expect(notice.message.contains(String(localized: "refusal.list.more \(hidden)")))
        }
    }

    private func change(_ date: String, _ kind: RefusedChange.Kind) -> RefusedChange {
        RefusedChange(date: date, time: "14:00", kind: kind)
    }

    private func when(_ date: String, _ time: String) -> String {
        let day = DateFormat.date.date(from: date).map(DateFormat.dayMonth.string(from:)) ?? date

        return "\(day), \(DateFormat.displayTime(time))"
    }
}
