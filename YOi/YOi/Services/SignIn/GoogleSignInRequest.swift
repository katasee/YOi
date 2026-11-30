import GoogleSignIn
import UIKit

struct GoogleSignInRequest: GoogleCredentialProvider {
    @MainActor func credential() async throws -> GoogleIDCredential? {
        guard GIDSignIn.sharedInstance.configuration != nil,
              let presenter = Self.topViewController() else { throw AccountError.generic }

        defer { GIDSignIn.sharedInstance.signOut() }

        let result: GIDSignInResult

        do {
            result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
        } catch let error as GIDSignInError where error.code == .canceled {
            return nil
        }

        guard let idToken = result.user.idToken?.tokenString else { throw AccountError.generic }

        return GoogleIDCredential(idToken: idToken, accessToken: result.user.accessToken.tokenString)
    }

    @MainActor private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        var controller = scene?.keyWindow?.rootViewController

        while let presented = controller?.presentedViewController {
            controller = presented
        }

        return controller
    }
}
