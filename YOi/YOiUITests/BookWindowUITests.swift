import XCTest

@MainActor
final class BookWindowUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testAddedWindowCanBeBooked() {
        let app = XCUIApplication.launchedOnFakes()

        app.showTomorrow()
        app.buttons["Add slots"].tap()
        let day = app.buttons[UITestDay.tomorrowNumber]
        XCTAssertTrue(day.waitForExistence(timeout: 5))
        day.tap()
        let hour = app.timeChip("10:00 AM")
        XCTAssertTrue(hour.waitForExistence(timeout: 5))
        hour.tap()
        app.buttons["Add 1 window"].tap()

        let window = app.dayRow(at: "10:00 AM", containing: "Free window")
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        window.tap()
        let guest = app.textFields["Name or handle — whatever works"]
        XCTAssertTrue(guest.waitForExistence(timeout: 5))
        guest.tap()
        guest.typeText("Ann")
        let match = app.buttons["Anna, @anna.brows"]
        XCTAssertTrue(match.waitForExistence(timeout: 5))
        match.tap()
        let popup = app.scrollViews.containing(.staticText, identifier: "Book a client")
        popup.staticTexts["Manicure"].tapWhenStill()
        app.buttons["Book"].tap()

        XCTAssertTrue(app.dayRow(at: "10:00 AM", containing: "Anna, Manicure").waitForExistence(timeout: 5))
    }
}
