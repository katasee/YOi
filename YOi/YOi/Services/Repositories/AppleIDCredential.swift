import Foundation

struct AppleIDCredential {
    let idToken: String
    let rawNonce: String
    let fullName: PersonNameComponents?
    let authorizationCode: String?
}
