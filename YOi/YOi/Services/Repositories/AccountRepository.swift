protocol AccountRepository {
    func reauthenticate(password: String) async throws
    func updatePassword(to newPassword: String) async throws
    func deleteAccount() async throws
}
