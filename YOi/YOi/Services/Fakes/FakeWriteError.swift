#if DEBUG
struct FakeWriteError: Error {
    static func throwIf(_ failsWrites: Bool) throws {
        if failsWrites {
            throw FakeWriteError()
        }
    }
}
#endif
