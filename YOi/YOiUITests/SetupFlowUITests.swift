import XCTest

final class SetupFlowUITests: XCTestCase {
    func testBackFromTheImportReturnsToTheBenefits() {
        let app = XCUIApplication()
        app.launchArguments = ["-setupFlow", "benefits", "-AppleLanguages", "(en)"]
        app.launch()

        let setUp = app.buttons["Set up quickly"]
        XCTAssertTrue(setUp.waitForExistence(timeout: 5))
        setUp.tap()

        let back = app.buttons["Back"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()

        XCTAssertTrue(setUp.waitForExistence(timeout: 5))
    }
}
