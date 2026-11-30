import AuthenticationServices
import SwiftUI

struct AppleSignInRequest: AppleCredentialProvider {
    let controller: AuthorizationController

    @MainActor func credential() async throws -> AppleIDCredential? {
        var nonce = AppleRequestNonce()
        let request = ASAuthorizationAppleIDProvider().createRequest()
        nonce.configure(request)

        let result: ASAuthorizationResult

        do {
            result = try await controller.performRequest(request)
        } catch let error as ASAuthorizationError where error.code == .canceled {
            return nil
        } catch {
            throw AccountError.generic
        }

        guard case .appleID(let appleID) = result,
              let credential = nonce.credential(from: appleID) else { throw AccountError.generic }

        return credential
    }
}
