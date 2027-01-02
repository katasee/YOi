import XCTest

@MainActor
final class SetupServicesUITests: XCTestCase {
    func testTypedPricesSurviveGoingBackToTheSameProfession() {
        let app = XCUIApplication.launchedOnSetup("profession")
        let brows = app.buttons["Brows and lashes"]
        XCTAssertTrue(brows.waitForExistence(timeout: 5))
        brows.tap()

        let next = app.buttons["Next"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertFalse(next.isEnabled)
        let price = app.textFields["Price"].firstMatch
        price.tap()
        price.typeText("150")

        app.buttons["Back"].tap()
        XCTAssertTrue(brows.waitForExistence(timeout: 5))
        brows.tapWhenStill()

        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertEqual(app.textFields.firstMatch.value as? String, "150")
    }

    func testOtherStartsWithHerOwnService() {
        let app = XCUIApplication.launchedOnSetup("profession")
        let other = app.buttons["Other"]
        XCTAssertTrue(app.buttons["Nails"].waitForExistence(timeout: 5))
        for _ in 1...5 where other.exists == false || other.isHittable == false {
            app.swipeUp()
        }
        other.tapWhenStill()

        XCTAssertTrue(app.textFields["Service name"].waitForExistence(timeout: 5))
    }
}
