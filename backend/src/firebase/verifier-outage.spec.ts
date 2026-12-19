import { FirebaseAppError } from 'firebase-admin/app';
import { FirebaseAuthError } from 'firebase-admin/auth';
import { isVerifierOutage } from './verifier-outage';

function authError(code: string, message = 'x'): FirebaseAuthError {
  return new FirebaseAuthError({ code, message });
}

function appError(code: string, message = 'x'): FirebaseAppError {
  return new FirebaseAppError({ code, message });
}

describe('isVerifierOutage', () => {
  it.each([
    [
      'a network error',
      appError(
        'network-error',
        'Error while making request: getaddrinfo ENOTFOUND. Error code: ENOTFOUND',
      ),
    ],
    ['a network timeout', appError('network-timeout')],
    ['an internal error', authError('internal-error')],
    [
      'a failed Google certs fetch',
      authError(
        'argument-error',
        'Error fetching public keys for Google certs: unavailable',
      ),
    ],
    [
      'a failed JWKS fetch',
      authError('argument-error', 'Error fetching Json Web Keys: timeout'),
    ],
    [
      'a failed request inside the key fetch',
      authError(
        'argument-error',
        'Error while making request: socket hang up. Error code: ECONNRESET',
      ),
    ],
    ['an error without a code', new Error('boom')],
    ['a thrown string', 'boom'],
  ])('treats %s as an outage', (_name, error) => {
    expect(isVerifierOutage(error)).toBe(true);
  });

  it.each([
    ['an expired token', authError('id-token-expired')],
    ['a revoked token', authError('id-token-revoked')],
    ['a disabled user', authError('user-disabled')],
    ['a deleted user', authError('user-not-found')],
    [
      'a token that does not decode',
      authError(
        'argument-error',
        'Decoding Firebase ID token failed. Make sure you passed the entire string JWT.',
      ),
    ],
    [
      'a bad signature',
      authError(
        'argument-error',
        'Firebase ID token has invalid signature. See https://firebase.google.com/docs/auth/admin/verify-id-tokens',
      ),
    ],
    [
      'an unknown key id',
      authError(
        'argument-error',
        'Firebase ID token has "kid" claim which does not correspond to a known public key.',
      ),
    ],
  ])('treats %s as a rejection', (_name, error) => {
    expect(isVerifierOutage(error)).toBe(false);
  });
});
