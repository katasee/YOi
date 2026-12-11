import XCTest

extension XCUIApplication {
    @MainActor
    static func launchedOnFakes() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting",
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US"
        ]
        app.launch()

        return app
    }

    @MainActor
    func dismissKeyboard() {
        let done = keyboards.count > 0 ? buttons["Done"] : nil
        if let done, done.exists {
            done.tap()
        }
    }
}
