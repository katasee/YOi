import XCTest

extension XCUIElement {
    @MainActor
    func tapWhenStill(timeout: TimeInterval = 5) {
        let deadline = Date.now.addingTimeInterval(timeout)
        var lastFrame = frame
        var isStill = false

        while isStill == false, Date.now < deadline {
            RunLoop.current.run(until: .now.addingTimeInterval(0.1))
            let currentFrame = frame
            isStill = currentFrame == lastFrame
            lastFrame = currentFrame
        }

        XCTAssertTrue(isStill)
        tap()
    }
}
