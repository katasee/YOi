import XCTest

@MainActor
final class SetupReviewUITests: XCTestCase {
    func testEveryQuestionIsAnsweredBeforeConfirming() {
        let app = XCUIApplication.launchedOnSetup("review")
        let confirm = app.buttons["Confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        XCTAssertFalse(confirm.isEnabled)

        app.buttons["Move it"].tap()

        let time = app.buttons["Other time"]
        XCTAssertTrue(time.waitForExistence(timeout: 5))
        time.tap()
        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)
        chooseHalfPastFive(in: app)
        save.tapWhenStill()

        XCTAssertTrue(app.staticTexts["Bookings at the same time"].waitForExistence(timeout: 5))
        row("Ніна", in: app).tapWhenStill()
        let delete = app.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        delete.tapWhenStill()

        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        XCTAssertFalse(confirm.isEnabled)
        done.tapWhenStill()

        XCTAssertTrue(app.staticTexts["All bookings"].waitForExistence(timeout: 5))
        XCTAssertTrue(confirm.isEnabled)
        confirm.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5))
    }

    func testAnEditedBookingIsShownInTheListAndKeptAfterAnotherProfession() {
        let app = XCUIApplication.launchedOnSetup("review")
        let booking = row("Іра", in: app)
        XCTAssertTrue(booking.waitForExistence(timeout: 5))
        booking.tapWhenStill()

        let name = app.textFields["Client"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tapWhenStill()
        name.typeText(" Kos")
        app.buttons["Save"].tapWhenStill()
        XCTAssertTrue(row("Kos", in: app).waitForExistence(timeout: 5))

        app.buttons["No"].tapWhenStill()
        let confirm = app.buttons["Confirm"]
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5))
        app.buttons["Back"].tap()
        XCTAssertTrue(row("Kos", in: app).waitForExistence(timeout: 5))
    }

    func testAMissedBookingIsAddedByHand() {
        let app = XCUIApplication.launchedOnSetup("review")
        let add = app.buttons["Add a booking"]
        XCTAssertTrue(app.buttons["Confirm"].waitForExistence(timeout: 5))
        app.swipeUp()
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tapWhenStill()

        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["New booking"].exists)
        let name = app.textFields["Client"]
        name.tapWhenStill()
        name.typeText("Zoe")
        chooseHalfPastFive(in: app)
        XCTAssertFalse(save.isEnabled)
        let today = Calendar.current.component(.day, from: .now)
        app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", \(today)")).firstMatch.tapWhenStill()
        save.tapWhenStill()

        XCTAssertTrue(row("Zoe", in: app).waitForExistence(timeout: 5))
    }

    private func chooseHalfPastFive(in app: XCUIApplication) {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Time")).firstMatch.tapWhenStill()
        let hours = app.pickerWheels.element(boundBy: 0)
        XCTAssertTrue(hours.waitForExistence(timeout: 5))
        hours.adjust(toPickerWheelValue: "17")
        app.pickerWheels.element(boundBy: 1).adjust(toPickerWheelValue: "30")
    }

    private func row(_ name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
    }
}
