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

    func testAProfessionOutsideTheTilesIsFoundBySearch() {
        let app = XCUIApplication.launchedOnSetup("profession")
        let other = app.buttons["Other"]
        XCTAssertTrue(other.waitForExistence(timeout: 5))
        other.tapWhenStill()

        let search = app.textFields["Profession or service"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("groom")
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Pet grooming")).firstMatch.tapWhenStill()

        XCTAssertTrue(app.staticTexts["Services and prices"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Next"].isEnabled)
    }
}
