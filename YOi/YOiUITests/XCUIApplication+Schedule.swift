import XCTest

enum UITestDay {
    static let now = Date.now

    static var tomorrow: Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
    }

    static var todayNumber: String {
        String(calendar.component(.day, from: now))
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
            let today = weekDayCell(UITestDay.todayNumber)
            XCTAssertTrue(today.waitForExistence(timeout: 5))
            today.swipeLeft()
        }

        let tomorrow = weekDayCell(UITestDay.tomorrowNumber)
        XCTAssertTrue(tomorrow.waitForExistence(timeout: 5))
        tomorrow.tap()
    }

    func timeChip(_ time: String) -> XCUIElement {
        buttons[time.clockLabel]
    }

    func dayRow(at time: String, containing text: String) -> XCUIElement {
        let predicate = NSPredicate(
            format: "label BEGINSWITH %@ AND label CONTAINS %@",
            time.clockLabel,
            text
        )

        return descendants(matching: .any).matching(predicate).firstMatch
    }

    private func weekDayCell(_ number: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", \(number)")).firstMatch
    }
}

private extension String {
    var clockLabel: String {
        replacing(" ", with: "\u{202F}")
    }
}
