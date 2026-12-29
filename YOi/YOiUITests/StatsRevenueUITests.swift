import XCTest

@MainActor
final class StatsRevenueUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testRevenueCountsPastBookings() {
        let app = XCUIApplication.launchedOnFakes()

        app.tabBars.buttons["Studio"].tap()
        let incomeCard = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Revenue for")).firstMatch
        XCTAssertTrue(incomeCard.waitForExistence(timeout: 5))
        incomeCard.tap()
        XCTAssertTrue(app.staticTexts["Revenue"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["PLN\u{00A0}450"].waitForExistence(timeout: 5))

        XCTAssertEqual(revenueValue(in: app), "PLN\u{00A0}450")
    }

    private func revenueValue(in app: XCUIApplication) -> String? {
        let labels = app.staticTexts.allElementsBoundByIndex.map(\.label)

        guard let title = labels.firstIndex(of: "Revenue") else { return nil }

        return labels.dropFirst(title + 1).first
    }
}
