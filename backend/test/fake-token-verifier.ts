import {
  TokenVerifier,
  VerifiedToken,
  VerifierUnavailableError,
} from '../src/auth/token-verifier';

export class FakeTokenVerifier implements TokenVerifier {
  verify(token: string): Promise<VerifiedToken> {
    const now = Math.floor(Date.now() / 1000);
    switch (token) {
      case 'good':
        return Promise.resolve(verified(now));
      case 'stale':
        return Promise.resolve(verified(now - 600));
      case 'down':
        return Promise.reject(
          new VerifierUnavailableError('app/network-error'),
        );
      default:
        return Promise.reject(new Error('auth/argument-error'));
    }
  }
}

function verified(authTime: number): VerifiedToken {
  return { uid: 'u1', email: 'a@b.c', emailVerified: true, authTime };
}
