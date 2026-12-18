import Foundation
import Testing
@testable import YOi

struct DigestPlannerTests {
    private let eight = ClockTime(minutesOfDay: 480)
    private var now: Date { TestDate.make(2026, 12, 18, 7, 59) }
    private var directory: ClientDirectory {
        ClientDirectory(
            clients: [Client(id: "anya", name: "Аня", createdAt: now)],
            isLoaded: true
        )
    }

    @Test func skipsEmptyAndFreeOnlyDays() {
        let days = plan(
            slots: [
                slot("2026-12-19", "10:00", client: "anya"),
                slot("2026-12-20", "11:00"),
            ]
        )

        #expect(days.map(\.date) == ["2026-12-19"])
    }

    @Test func mergesBookingsAndPlansInTimeOrder() {
        let days = plan(
            slots: [
                slot("2026-12-19", "10:00", client: "anya"),
                slot("2026-12-19", "08:30", note: "мама"),
            ],
            plans: [planEvent("2026-12-19", "09:00")]
        )

        #expect(days.first?.entries.map(\.time) == ["08:30", "09:00", "10:00"])
        #expect(days.first?.bookingCount == 2)
        #expect(days.first?.planCount == 1)
    }

    @Test func todayOnlyBeforeChosenTime() {
        let slots = [slot("2026-12-18", "12:00", client: "anya")]

        #expect(plan(slots: slots).map(\.date) == ["2026-12-18"])
        #expect(plan(slots: slots, now: TestDate.make(2026, 12, 18, 8)).isEmpty)
    }

    @Test func stopsAtThirtyDays() {
        let days = plan(
            slots: [
                slot("2027-01-16", "10:00", client: "anya"),
                slot("2027-01-17", "10:00", client: "anya"),
            ]
        )

        #expect(days.map(\.date) == ["2027-01-16"])
    }

    @Test func skipsPastDays() {
        let days = plan(slots: [slot("2026-12-17", "10:00", client: "anya")])

        #expect(days.isEmpty)
    }

    @Test func deletedClientUsesDirectoryName() {
        let days = plan(slots: [slot("2026-12-19", "10:00", client: "gone", service: "Манікюр")])

        let expected = DigestEntry.Kind.booking(
            guest: String(localized: "schedule.slot.clientDeleted"),
            service: "Манікюр"
        )
        #expect(days.first?.entries.first?.kind == expected)
    }

    @Test func noteBookingKeepsNote() {
        let days = plan(slots: [slot("2026-12-19", "10:00", note: "мама")])

        #expect(days.first?.entries.first?.kind == .booking(guest: "мама", service: nil))
    }

    @Test func planEntryCarriesEmojiAndName() {
        let days = plan(plans: [planEvent("2026-12-19", "09:00")])

        #expect(days.first?.entries.first?.kind == .plan(emoji: "🏋️", name: "Спортзал"))
    }

    private func plan(
        slots: [Slot] = [],
        plans: [PlanEvent] = [],
        now: Date? = nil
    ) -> [DigestDay] {
        DigestPlanner.days(
            slots: slots,
            plans: plans,
            clients: directory,
            time: eight,
            now: now ?? self.now
        )
    }

    private func slot(
        _ date: String,
        _ time: String,
        client: String? = nil,
        note: String? = nil,
        service: String? = nil
    ) -> Slot {
        Slot(
            id: "\(date)-\(time)",
            date: date,
            time: time,
            clientId: client,
            note: note,
            serviceName: service
        )
    }

    private func planEvent(_ date: String, _ start: String) -> PlanEvent {
        PlanEvent(
            id: "plan-\(date)-\(start)",
            date: date,
            startTime: start,
            endTime: "23:00",
            emoji: "🏋️",
            name: "Спортзал"
        )
    }
}
