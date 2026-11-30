import AuthenticationServices
import CryptoKit

struct AppleRequestNonce {
    private var rawNonce: String?

    mutating func configure(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = Self.hex(Self.randomBytes(count: 32))
        rawNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.hex(SHA256.hash(data: Data(nonce.utf8)))
    }

    func credential(from authorization: ASAuthorization) -> AppleIDCredential? {
        guard let appleID = authorization.credential as? ASAuthorizationAppleIDCredential else { return nil }

        return credential(from: appleID)
    }

    func credential(from appleID: ASAuthorizationAppleIDCredential) -> AppleIDCredential? {
        guard let tokenData = appleID.identityToken,
              let idToken = String(data: tokenData, encoding: .utf8),
              let rawNonce else { return nil }

        return AppleIDCredential(
            idToken: idToken,
            rawNonce: rawNonce,
            fullName: appleID.fullName,
            authorizationCode: appleID.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
        )
    }

    private static func randomBytes(count: Int) -> [UInt8] {
        var generator = SystemRandomNumberGenerator()
        return (0..<count).map { _ in UInt8.random(in: .min ... .max, using: &generator) }
    }

    private static func hex(_ bytes: some Sequence<UInt8>) -> String {
        bytes.map { byte in
            let digits = String(byte, radix: 16)
            return byte < 16 ? "0" + digits : digits
        }
        .joined()
    }
}
