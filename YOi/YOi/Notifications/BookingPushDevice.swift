import Foundation

@MainActor
final class BookingPushDevice {
    private enum Key {
        static let isOn = "bookingPush.isOn"
        static let token = "bookingPush.token"
    }

    private let registrar: PushRegistrar
    private let repository: DeviceRepository
    private let defaults: UserDefaults
    private let removalTimeout: Duration
    private var forgetCount = 0

    init(
        registrar: PushRegistrar,
        repository: DeviceRepository,
        defaults: UserDefaults = .standard,
        removalTimeout: Duration = .seconds(3)
    ) {
        self.registrar = registrar
        self.repository = repository
        self.defaults = defaults
        self.removalTimeout = removalTimeout
    }

    var isOn: Bool {
        defaults.bool(forKey: Key.isOn)
    }

    func connect() async throws {
        let startedAt = forgetCount

        do {
            let token = try await registrar.register()
            guard startedAt == forgetCount else { throw CancellationError() }

            try await repository.save(token: token)

            guard startedAt == forgetCount else {
                await remove(token)
                throw CancellationError()
            }

            defaults.set(true, forKey: Key.isOn)
            defaults.set(token, forKey: Key.token)
        } catch {
            if startedAt == forgetCount, isOn == false {
                registrar.unregister()
            }

            throw error
        }
    }

    func disconnect() async {
        let token = defaults.string(forKey: Key.token)
        forget()

        if let token {
            await remove(token)
        }
    }

    func forget() {
        forgetCount += 1
        defaults.removeObject(forKey: Key.isOn)
        defaults.removeObject(forKey: Key.token)
        registrar.unregister()
    }

    private func remove(_ token: String) async {
        let (finished, continuation) = AsyncStream<Void>.makeStream()

        let removal = Task {
            try? await repository.remove(token: token)
            continuation.finish()
        }
        let timer = Task { [removalTimeout] in
            try? await Task.sleep(for: removalTimeout)
            continuation.finish()
        }

        for await _ in finished {}
        timer.cancel()
        removal.cancel()
    }
}
