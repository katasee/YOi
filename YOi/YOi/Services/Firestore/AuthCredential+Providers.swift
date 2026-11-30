import FirebaseAuth

extension AuthCredential {
    static func apple(_ credential: AppleIDCredential) -> AuthCredential {
        OAuthProvider.appleCredential(
            withIDToken: credential.idToken,
            rawNonce: credential.rawNonce,
            fullName: credential.fullName
        )
    }

    static func google(_ credential: GoogleIDCredential) -> AuthCredential {
        GoogleAuthProvider.credential(
            withIDToken: credential.idToken,
            accessToken: credential.accessToken
        )
    }
}
