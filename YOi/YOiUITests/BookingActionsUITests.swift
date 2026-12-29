import XCTest

@MainActor
final class BookingActionsUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testRescheduleMovesBookingToFreeWindow() {
        let app = XCUIApplication.launchedOnFakes()

        openTomorrowBooking(in: app)
        app.buttons["Reschedule"].tap()
        let target = app.timeChip("3:00 PM")
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        target.tap()
        app.buttons["Reschedule"].tap()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        done.tap()

        XCTAssertTrue(app.dayRow(at: "3:00 PM", containing: "Anna").waitForExistence(timeout: 5))
        XCTAssertTrue(app.dayRow(at: "1:00 PM", containing: "Free window").waitForExistence(timeout: 5))
    }

    func testCancelFreesTheWindow() {
        let app = XCUIApplication.launchedOnFakes()

        openTomorrowBooking(in: app)
        app.buttons["Cancel booking"].tap()
        let confirm = app.alerts.buttons["Cancel booking"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        closeMessageStep(in: app)

        XCTAssertTrue(app.dayRow(at: "1:00 PM", containing: "Free window").waitForExistence(timeout: 5))
        XCTAssertFalse(app.dayRow(at: "1:00 PM", containing: "Anna").exists)
    }

    func testDeletingABookedWindowOffersTheMessage() {
        let app = XCUIApplication.launchedOnFakes()

        app.showTomorrow()
        let booking = app.dayRow(at: "1:00 PM", containing: "Anna")
        XCTAssertTrue(booking.waitForExistence(timeout: 5))
        booking.swipeLeft()
        app.buttons["trash"].firstMatch.tap()
        let confirm = app.alerts.buttons["Delete"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        closeMessageStep(in: app)

        XCTAssertTrue(app.dayRow(at: "3:00 PM", containing: "Free window").waitForExistence(timeout: 5))
        XCTAssertFalse(booking.exists)
    }

    private func closeMessageStep(in app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["Message copied"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["The client doesn't know about the cancellation yet. Please send this message."].exists)
        app.buttons["Done"].tap()
    }

    private func openTomorrowBooking(in app: XCUIApplication) {
        app.showTomorrow()
        let booking = app.dayRow(at: "1:00 PM", containing: "Anna")
        XCTAssertTrue(booking.waitForExistence(timeout: 5))
        booking.tap()
        XCTAssertTrue(app.buttons["Reschedule"].waitForExistence(timeout: 5))
    }
}
