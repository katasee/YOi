import FirebaseFirestore
import Foundation
import Testing
@testable import YOi

struct ListenerStreamTests {
    @Test func unreadableSnapshotFailsTheStream() async {
        let stream = AsyncThrowingStream<Int, Error>.listening { onSnapshot in
            onSnapshot("text", nil)
            return FakeRegistration()
        } read: { (_: String) in
            throw UnreadableSnapshot()
        }

        await #expect(throws: UnreadableSnapshot.self) {
            for try await _ in stream {}
        }
    }
}

private struct UnreadableSnapshot: Error {}

private final class FakeRegistration: NSObject, ListenerRegistration {
    func remove() {}
}
