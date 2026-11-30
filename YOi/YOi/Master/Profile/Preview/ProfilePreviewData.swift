import Foundation

#if DEBUG
enum ProfilePreviewData {
    static let password = "secret1"

    static let profile = UserProfile(uid: "preview-master", name: "Марія", email: "maria@example.com")

    static let appleCredential = AppleIDCredential(
        idToken: "preview-token",
        rawNonce: "preview-nonce",
        fullName: nil,
        authorizationCode: "preview-code"
    )
}
#endif
