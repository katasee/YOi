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
        app.launchEnvironment = [
            "UITEST_NOW": String(UITestDay.now.timeIntervalSince1970),
            "TZ": TimeZone.current.identifier
        ]
        app.launch()

        return app
    }

    @MainActor
    static func launchedOnSetup(_ screen: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-setupFlow", screen, "-AppleLanguages", "(en)"]
        app.launch()

        return app
    }
}
