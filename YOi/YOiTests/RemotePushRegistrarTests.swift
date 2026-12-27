import Foundation
import Testing
@testable import YOi

@MainActor
struct RemotePushRegistrarTests {
    @Test func theTokenIsLowercaseHex() async throws {
        let registrar = makeRegistrar()
        let registering = Task { try await registrar.register() }
        await settle()

        registrar.received(Data([0x0A, 0xFF]))

        #expect(try await registering.value == "0aff")
    }

    @Test func aFailureIsGeneric() async {
        let registrar = makeRegistrar()
        let registering = Task { try await registrar.register() }
        await settle()

        registrar.failed()

        await #expect(throws: DeviceError.generic) { try await registering.value }
    }

    @Test func silenceIsNetworkAndALateTokenDoesNothing() async {
        let registrar = makeRegistrar(timeout: .milliseconds(50))

        await #expect(throws: DeviceError.network) { try await registrar.register() }

        registrar.received(Data([0x0A]))
    }

    @Test func aSecondRequestEndsTheFirst() async throws {
        let registrar = makeRegistrar()
        let first = Task { try await registrar.register() }
        await settle()
        let second = Task { try await registrar.register() }
        await settle()

        registrar.received(Data([0x0A]))

        await #expect(throws: DeviceError.generic) { try await first.value }
        #expect(try await second.value == "0a")
    }

    private func makeRegistrar(timeout: Duration = .seconds(5)) -> RemotePushRegistrar {
        RemotePushRegistrar(
            timeout: timeout,
            start: {},
            stop: {}
        )
    }
}
