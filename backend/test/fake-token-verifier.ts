import {
  TokenVerifier,
  VerifiedToken,
  VerifierUnavailableError,
} from '../src/auth/token-verifier';

export class FakeTokenVerifier implements TokenVerifier {
  verify(token: string): Promise<VerifiedToken> {
    if (token === 'down') {
      return Promise.reject(new VerifierUnavailableError('app/network-error'));
    }
    if (token !== 'good') {
      return Promise.reject(new Error('auth/argument-error'));
    }
    return Promise.resolve({
      uid: 'u1',
      email: 'a@b.c',
      emailVerified: true,
      authTime: 1700000000,
    });
  }
}
