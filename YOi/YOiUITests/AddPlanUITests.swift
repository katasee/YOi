import XCTest

@MainActor
final class AddPlanUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testAddedPlanAppearsInDay() {
        let app = XCUIApplication.launchedOnFakes()

        app.showTomorrow()
        let quickAdd = app.buttons["Quick add"]
        XCTAssertTrue(quickAdd.waitForExistence(timeout: 5))
        quickAdd.tap()
        let plans = app.buttons["My plans"]
        XCTAssertTrue(plans.waitForExistence(timeout: 5))
        plans.tap()
        let template = app.buttons["🏋️ Gym"]
        XCTAssertTrue(template.waitForExistence(timeout: 5))
        template.tap()
        app.buttons["Add"].tap()

        XCTAssertTrue(app.dayRow(at: "10:00 AM", containing: "Gym").waitForExistence(timeout: 5))
    }
}
