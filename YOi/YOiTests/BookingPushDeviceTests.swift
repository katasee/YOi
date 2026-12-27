import Foundation
import Testing
@testable import YOi

@MainActor
struct BookingPushDeviceTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let registrar = FakePushRegistrar(token: "0aff")
    private let repository = FakeDeviceRepository()

    @Test func connectOutlivesARelaunch() async throws {
        #expect(makeDevice().isOn == false)

        try await makeDevice().connect()

        #expect(makeDevice().isOn)
        #expect(repository.tokens == ["0aff"])
    }

    @Test func aRefusedSaveLeavesThePhoneOff() async {
        repository.error = .network
        let device = makeDevice()

        await #expect(throws: DeviceError.network) { try await device.connect() }

        #expect(device.isOn == false)
        #expect(registrar.unregisterCount == 1)
    }

    @Test func aFailedRefreshKeepsThePhoneOn() async throws {
        let device = makeDevice()
        try await device.connect()
        repository.error = .network

        await #expect(throws: DeviceError.network) { try await device.connect() }

        #expect(device.isOn)
        #expect(registrar.unregisterCount == 0)
    }

    @Test func disconnectRemovesTheToken() async throws {
        let device = makeDevice()
        try await device.connect()

        await device.disconnect()

        #expect(device.isOn == false)
        #expect(repository.tokens.isEmpty)
        #expect(registrar.unregisterCount == 1)
    }

    @Test func disconnectOfflineStillTurnsOff() async throws {
        let device = makeDevice()
        try await device.connect()
        repository.error = .network

        await device.disconnect()

        #expect(makeDevice().isOn == false)
        #expect(registrar.unregisterCount == 1)
    }

    @Test func aHangingServerDoesNotHoldDisconnect() async throws {
        let device = makeDevice()
        try await device.connect()
        repository.removeDelay = .seconds(5)
        let start = ContinuousClock.now

        await device.disconnect()

        #expect(ContinuousClock.now - start < .seconds(2))
    }

    @Test func disconnectWhileConnectingWins() async throws {
        repository.saveDelay = .milliseconds(100)
        let device = makeDevice()
        let connecting = Task { try await device.connect() }
        await eventually { repository.saveCount == 1 }

        await device.disconnect()

        await #expect(throws: CancellationError.self) { try await connecting.value }
        #expect(device.isOn == false)
        #expect(repository.tokens.isEmpty)
    }

    @Test func aStaleConnectKeepsTheTokenOfANewerOne() async throws {
        repository.saveDelay = .milliseconds(200)
        let device = makeDevice()
        let stale = Task { try await device.connect() }
        await eventually { repository.saveCount == 1 }
        device.forget()
        repository.saveDelay = nil

        try await device.connect()

        await #expect(throws: CancellationError.self) { try await stale.value }
        #expect(device.isOn)
        #expect(repository.tokens == ["0aff"])
    }

    private func makeDevice() -> BookingPushDevice {
        BookingPushDevice(
            registrar: registrar,
            repository: repository,
            defaults: defaults,
            removalTimeout: .milliseconds(100)
        )
    }
}
