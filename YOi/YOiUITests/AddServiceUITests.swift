import XCTest

@MainActor
final class AddServiceUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testAddedServiceAppearsInMyServices() {
        let app = XCUIApplication.launchedOnFakes()

        app.tabBars.buttons["Stats"].tap()
        app.buttons["My Services"].tap()
        XCTAssertTrue(app.staticTexts["No services yet"].waitForExistence(timeout: 5))

        app.buttons["Add service"].tap()
        let name = app.textFields["Service name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Gel manicure")
        let price = app.textFields["450"]
        price.tap()
        price.typeText("500")
        app.buttons["Done"].tap()
        XCTAssertFalse(app.keyboards.element.exists)
        app.buttons["Add"].tap()

        XCTAssertTrue(app.staticTexts["Gel manicure"].waitForExistence(timeout: 5))
    }
}
