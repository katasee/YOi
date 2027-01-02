#if DEBUG
import Foundation

enum ReviewPreviewData {
    static let crossedOut = entry(1, "11:00", "Ліза", "Укладка", 90, doubts: [.crossedOut])
    static let unreadTime = entry(4, nil, "Катя", "Стрижка", 120, timeChoices: ["16:00", "18:00"])
    static let clash = [
        entry(3, "16:00", "Настя", "Стрижка", 120),
        entry(3, "16:00", "Ніна", "Фарбування", 340)
    ]

    static func entries() -> [ImportedEntry] {
        [
            crossedOut,
            unreadTime,
            entry(1, "10:00", "Оля", "Стрижка", 120),
            entry(1, "14:00", "Марта", "Фарбування", 340),
            entry(2, "15:00", "Іра", "Укладка", 90, doubts: [.time]),
            entry(5, "12:00", "Оля", "Зачіска", 150),
            entry(6, "12:00", "Марта", nil, nil),
            entry(2, "09:00", "Стоматолог", nil, nil, isIncluded: false),
            entry(5, "19:00", "День народження мами", nil, nil, isIncluded: false)
        ] + clash
    }

    private static func entry(
        _ day: Int,
        _ time: String?,
        _ name: String,
        _ service: String?,
        _ price: Int?,
        doubts: Set<ImportDoubt> = [],
        timeChoices: [String] = [],
        isIncluded: Bool = true
    ) -> ImportedEntry {
        ImportedEntry(
            id: UUID(),
            date: DateFormat.calendar.date(byAdding: .day, value: day, to: .now).map(DateFormat.date.string(from:)),
            time: time,
            name: name,
            service: service,
            price: price,
            source: isIncluded ? .photo : .calendar(eventId: name),
            doubts: doubts,
            timeChoices: timeChoices,
            isIncluded: isIncluded
        )
    }
}

extension ReviewViewModel {
    static var sample: ReviewViewModel {
        ReviewViewModel(
            entries: ReviewPreviewData.entries(),
            questions: [
                .crossedOut(ReviewPreviewData.crossedOut),
                .missingTime(ReviewPreviewData.unreadTime),
                .sameTime(ReviewPreviewData.clash),
                .repeatedNames([
                    RepeatedName(id: "марта", name: "Марта", count: 2),
                    RepeatedName(id: "оля", name: "Оля", count: 2)
                ])
            ],
            profession: "перукар"
        )
    }
}
#endif
