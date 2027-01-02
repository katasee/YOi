import XCTest

@MainActor
final class SetupImportUITests: XCTestCase {
    func testTextIsSentOnlyAfterConsent() {
        let app = launchedOnImport()
        app.buttons["Paste text, From the notes on your phone"].tap()

        let editor = app.textViews.firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Next"].isEnabled)
        editor.tap()
        editor.typeText("Tue 5")
        app.buttons["Next"].tapWhenStill()

        let agree = app.buttons["I agree"]
        XCTAssertTrue(agree.waitForExistence(timeout: 5))
        app.buttons["Not now"].tap()
        XCTAssertTrue(agree.waitForNonExistence(timeout: 5))
        XCTAssertEqual(editor.value as? String, "Tue 5")

        app.buttons["Next"].tapWhenStill()
        XCTAssertTrue(agree.waitForExistence(timeout: 5))
        agree.tap()

        XCTAssertTrue(editor.waitForNonExistence(timeout: 5))
        app.buttons["Back"].tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertEqual(editor.value as? String, "Tue 5")
    }

    func testAConnectedCalendarIsShownOnTheImport() {
        let app = launchedOnImport()
        XCTAssertTrue(app.buttons["Skip"].exists)
        app.buttons["Google"].tap()

        let next = app.buttons["Next"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        next.tap()
        let agree = app.buttons["I agree"]
        XCTAssertTrue(agree.waitForExistence(timeout: 5))
        agree.tap()

        XCTAssertTrue(app.buttons["Connected"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Skip"].exists)
        next.tap()
        XCTAssertTrue(app.buttons["Connected"].waitForNonExistence(timeout: 5))
    }

    func testPagesAreReadAfterConsentAndCanBeStopped() {
        let app = launched(on: "photo")

        let read = app.buttons["Read"]
        XCTAssertTrue(read.waitForExistence(timeout: 5))
        app.buttons["Remove the page"].firstMatch.tap()
        read.tap()
        let agree = app.buttons["I agree"]
        XCTAssertTrue(agree.waitForExistence(timeout: 5))
        agree.tap()

        let check = app.buttons["Go to the check"]
        XCTAssertTrue(check.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["5"].waitForExistence(timeout: 5))
        XCTAssertTrue(check.isEnabled)

        app.buttons["Stop"].tap()
        XCTAssertTrue(read.waitForExistence(timeout: 5))
    }

    private func launchedOnImport() -> XCUIApplication {
        let app = launched(on: "importing")
        XCTAssertTrue(app.buttons["Google"].waitForExistence(timeout: 5))
        return app
    }

    private func launched(on screen: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-setupFlow", screen, "-AppleLanguages", "(en)"]
        app.launch()
        return app
    }
}
