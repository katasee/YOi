export interface VerifiedToken {
  uid: string;
  email?: string;
  emailVerified: boolean;
  authTime: number;
}

export interface TokenVerifier {
  verify(token: string): Promise<VerifiedToken>;
}

export const TOKEN_VERIFIER = Symbol('TOKEN_VERIFIER');

export type VerifiedUser = Pick<VerifiedToken, 'uid' | 'email' | 'authTime'>;

export class VerifierUnavailableError extends Error {
  constructor(readonly code: string) {
    super(`Token check unavailable: ${code}`);
    this.name = 'VerifierUnavailableError';
  }
}
