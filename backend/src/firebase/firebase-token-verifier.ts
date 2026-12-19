import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { DecodedIdToken, getAuth } from 'firebase-admin/auth';
import {
  TokenVerifier,
  VerifiedToken,
  VerifierUnavailableError,
} from '../auth/token-verifier';
import { FIREBASE_APP } from './firebase-app';
import { errorCode, isVerifierOutage } from './verifier-outage';

@Injectable()
export class FirebaseTokenVerifier implements TokenVerifier {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  async verify(token: string): Promise<VerifiedToken> {
    const decoded = await this.decode(token);
    return {
      uid: decoded.uid,
      email: decoded.email,
      emailVerified: decoded.email_verified === true,
      authTime: decoded.auth_time,
    };
  }

  private async decode(token: string): Promise<DecodedIdToken> {
    try {
      return await getAuth(this.app).verifyIdToken(token, true);
    } catch (error) {
      if (isVerifierOutage(error)) {
        throw new VerifierUnavailableError(errorCode(error) ?? 'unknown');
      }
      throw error;
    }
  }
}
