import XCTest

@MainActor
final class SetupServicesUITests: XCTestCase {
    func testTypedPricesSurviveAnotherProfession() {
        let app = XCUIApplication.launchedOnSetup("profession")
        let nails = app.buttons["Nails"]
        XCTAssertTrue(nails.waitForExistence(timeout: 5))
        let next = app.buttons["Next"]
        XCTAssertFalse(next.isEnabled)
        nails.tap()
        next.tap()

        XCTAssertTrue(app.staticTexts["Services and prices"].waitForExistence(timeout: 5))
        XCTAssertFalse(next.isEnabled)
        let price = app.textFields["Price"].firstMatch
        price.tap()
        price.typeText("150")

        app.buttons["Back"].tap()
        let hair = app.buttons["Hair"]
        XCTAssertTrue(hair.waitForExistence(timeout: 5))
        hair.tapWhenStill()
        next.tap()

        XCTAssertTrue(app.staticTexts["Services and prices"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.textFields.firstMatch.value as? String, "150")
    }

    func testOtherStartsWithHerOwnService() {
        let app = XCUIApplication.launchedOnSetup("profession")
        XCTAssertTrue(app.buttons["Nails"].waitForExistence(timeout: 5))
        let other = app.buttons["Other"]
        for _ in 1...5 where other.exists == false || other.isHittable == false {
            app.swipeUp()
        }
        other.tapWhenStill()
        app.buttons["Next"].tap()

        XCTAssertTrue(app.textFields["Service name"].waitForExistence(timeout: 5))
    }
}
