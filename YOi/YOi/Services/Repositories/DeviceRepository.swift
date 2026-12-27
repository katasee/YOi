enum DeviceError: Error {
    case network
    case generic
}

protocol DeviceRepository {
    func save(token: String) async throws
    func remove(token: String) async throws
}
