import XCTest

@MainActor
final class AddClientUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testAddedClientAppearsInClients() {
        let app = XCUIApplication.launchedOnFakes()

        app.tabBars.buttons["Clients"].tap()
        XCTAssertTrue(app.staticTexts["No clients yet"].waitForExistence(timeout: 5))

        app.buttons["Add client"].tap()
        let handle = app.textFields["handle"]
        XCTAssertTrue(handle.waitForExistence(timeout: 5))
        handle.tap()
        handle.typeText("olya.nails")
        let name = app.textFields["Name"]
        name.tap()
        name.typeText("Olya")
        app.buttons["Done"].tap()
        XCTAssertFalse(app.keyboards.element.exists)
        app.buttons["Add"].tap()

        XCTAssertTrue(app.staticTexts["Olya"].waitForExistence(timeout: 5))
    }
}
