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
}
