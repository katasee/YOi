import Foundation

final class ServerUserDataRepository: UserDataRepository {
    private let accountRepository: AccountRepository
    private let api: YOiAPI

    init(accountRepository: AccountRepository = FirebaseAccountRepository(), api: YOiAPI = YOiAPI()) {
        self.accountRepository = accountRepository
        self.api = api
    }

    func deleteAllData() async throws {
        let idToken = try await accountRepository.idToken()

        do {
            try await api.deleteAccount(idToken: idToken)
        } catch HTTPError.status(401, _) {
            throw AccountError.requiresRecentLogin
        } catch is URLError {
            throw AccountError.network
        } catch {
            throw AccountError.generic
        }
    }
}
