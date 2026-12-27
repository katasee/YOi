import UIKit

@MainActor
final class RemotePushRegistrar: PushRegistrar {
    private let timeout: Duration
    private let start: @MainActor () -> Void
    private let stop: @MainActor () -> Void
    private var continuation: CheckedContinuation<String, Error>?
    private var timer: Task<Void, Never>?

    init(
        timeout: Duration = .seconds(10),
        start: @escaping @MainActor () -> Void = { UIApplication.shared.registerForRemoteNotifications() },
        stop: @escaping @MainActor () -> Void = { UIApplication.shared.unregisterForRemoteNotifications() }
    ) {
        self.timeout = timeout
        self.start = start
        self.stop = stop
    }

    func register() async throws -> String {
        finish(.failure(DeviceError.generic))

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            startTimer()
            start()
        }
    }

    func unregister() {
        finish(.failure(DeviceError.generic))
        stop()
    }

    func received(_ token: Data) {
        finish(.success(token.map(Self.hex).joined()))
    }

    func failed() {
        finish(.failure(DeviceError.generic))
    }

    private static func hex(_ byte: UInt8) -> String {
        let digits = String(byte, radix: 16)

        return digits.count == 1 ? "0" + digits : digits
    }

    private func startTimer() {
        timer = Task { [timeout] in
            guard (try? await Task.sleep(for: timeout)) != nil else { return }

            finish(.failure(DeviceError.network))
        }
    }

    private func finish(_ result: Result<String, Error>) {
        timer?.cancel()
        timer = nil
        continuation?.resume(with: result)
        continuation = nil
    }
}
