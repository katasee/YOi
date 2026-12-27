import Foundation
import Testing
@testable import YOi

struct YOiAPITests {
    @Test func deleteSendsMethodURLBearerAndTimeout() async throws {
        let recorder = RecordingFetch([(204, "")])

        try await api(recorder).deleteAccount(idToken: "token")
        let request = recorder.requests.first

        #expect(recorder.requests.count == 1)
        #expect(request?.httpMethod == "DELETE")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/account")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(request?.timeoutInterval == 30)
    }

    @Test func saveBookingPageSendsMethodURLAndBearer() async throws {
        let answer = #"{"isEnabled":true,"slug":"anna","displayName":"Anna","timeZone":"Europe/Kyiv"}"#
        let recorder = RecordingFetch([(200, answer)])
        let sent = BookingPageDocument(
            page: BookingPage(isEnabled: true, slug: "Anna", displayName: "Anna", about: "Brows"),
            timeZone: "Europe/Kyiv"
        )

        let saved = try await api(recorder).saveBookingPage(sent, idToken: "token")
        let request = recorder.requests.first
        let body = try JSONDecoder().decode(BookingPageDocument.self, from: request?.httpBody ?? Data())

        #expect(request?.httpMethod == "PUT")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/booking-page")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(body == sent)
        #expect(saved.page == BookingPage(isEnabled: true, slug: "anna", displayName: "Anna"))
    }

    @Test func slugCheckSendsMethodURLAndBearer() async throws {
        let recorder = RecordingFetch([(200, #"{"isFree":true}"#)])

        let isFree = try await api(recorder).isSlugFree("anna.b-1", idToken: "token")
        let request = recorder.requests.first

        #expect(isFree)
        #expect(request?.httpMethod == "GET")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/booking-page/slugs/anna.b-1")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    @Test func saveDeviceSendsMethodURLBearerAndBody() async throws {
        let recorder = RecordingFetch([(204, "")])
        let sent = DeviceDocument(environment: .sandbox, language: "uk")

        try await api(recorder).saveDevice(
            sent,
            token: "0aff",
            idToken: "token"
        )
        let request = recorder.requests.first
        let body = try JSONDecoder().decode([String: String].self, from: request?.httpBody ?? Data())

        #expect(request?.httpMethod == "PUT")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/devices/0aff")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        #expect(body == ["environment": "sandbox", "language": "uk"])
    }

    @Test func removeDeviceSendsMethodURLAndBearer() async throws {
        let recorder = RecordingFetch([(204, "")])

        try await api(recorder).removeDevice(token: "0aff", idToken: "token")
        let request = recorder.requests.first

        #expect(request?.httpMethod == "DELETE")
        #expect(request?.url?.absoluteString == "https://api.getyoi.app/devices/0aff")
        #expect(request?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    }

    private func api(_ recorder: RecordingFetch) -> YOiAPI {
        YOiAPI(webService: WebService { recorder.respond(to: $0) })
    }
}
