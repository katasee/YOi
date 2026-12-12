import SwiftUI
import Testing
@testable import YOi

struct ColorHexTests {
    @Test(arguments: ["#4285F4", "4285f4", "#0b8043"])
    func acceptsSixHexDigits(_ hex: String) {
        #expect(Color(hex: hex) != nil)
    }

    @Test(arguments: ["", "#428", "#4285F4FF", "zzzzzz", "#GG85F4", "##4285F4", "+4285F"])
    func rejectsAnythingElse(_ hex: String) {
        #expect(Color(hex: hex) == nil)
    }
}
