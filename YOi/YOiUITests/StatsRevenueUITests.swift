import XCTest

@MainActor
final class StatsRevenueUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testRevenueCountsPastBookings() {
        let app = XCUIApplication.launchedOnFakes()

        app.tabBars.buttons["Stats"].tap()
        XCTAssertTrue(app.staticTexts["Revenue"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["PLN\u{00A0}450"].waitForExistence(timeout: 5))
    }
}
