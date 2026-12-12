import XCTest

enum UITestDay {
    static var tomorrow: Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
    }

    static var tomorrowNumber: String {
        String(calendar.component(.day, from: tomorrow))
    }

    static var isTomorrowInNextWeek: Bool {
        calendar.component(.weekday, from: tomorrow) == calendar.firstWeekday
    }

    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        return calendar
    }
}

extension XCUIApplication {
    func showTomorrow() {
        if UITestDay.isTomorrowInNextWeek {
            buttons["Forward"].tap()
        } else {
            buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", \(UITestDay.tomorrowNumber)")).firstMatch.tap()
        }
    }

    func timeChip(_ time: String) -> XCUIElement {
        buttons[time.clockLabel]
    }

    func dayRow(at time: String, containing text: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", time.clockLabel, text)).firstMatch
    }
}

private extension String {
    var clockLabel: String {
        replacing(" ", with: "\u{202F}")
    }
}
