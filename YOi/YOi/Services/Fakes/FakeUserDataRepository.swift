import Foundation

#if DEBUG
final class FakeUserDataRepository: UserDataRepository {
    private let error: Error?

    private(set) var isDeleted = false

    init(error: Error? = nil) {
        self.error = error
    }

    func deleteAllData() async throws {
        if let error { throw error }

        isDeleted = true
    }
}
#endif
