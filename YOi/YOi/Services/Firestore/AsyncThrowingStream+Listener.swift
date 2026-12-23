import FirebaseFirestore

extension AsyncThrowingStream where Failure == any Error {
    static func listening<Snapshot>(
        _ register: (@escaping (Snapshot?, (any Error)?) -> Void) throws -> ListenerRegistration,
        read: @escaping (Snapshot) throws -> Element
    ) -> Self {
        let (stream, continuation) = makeStream(
            of: Element.self,
            bufferingPolicy: .bufferingNewest(1)
        )

        do {
            let listener = try register { snapshot, error in
                guard let snapshot else {
                    continuation.finish(throwing: error)
                    return
                }

                do {
                    continuation.yield(try read(snapshot))
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in listener.remove() }
        } catch {
            continuation.finish(throwing: error)
        }

        return stream
    }
}
