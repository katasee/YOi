import XCTest

@MainActor
final class AddServiceUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testAddedServiceAppearsInMyServices() {
        let app = XCUIApplication.launchedOnFakes()

        app.tabBars.buttons["Studio"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "My Services")).firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Manicure"].waitForExistence(timeout: 5))

        app.buttons["Add service"].tap()
        let name = app.textFields["Service name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Gel manicure")
        let price = app.textFields["450"]
        price.tap()
        price.typeText("500")
        app.buttons["💄"].tap()
        app.buttons["Add"].tap()

        XCTAssertTrue(app.staticTexts["Gel manicure"].waitForExistence(timeout: 5))
        XCTAssertTrue(name.waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.buttons["💄"].exists)
    }
}
