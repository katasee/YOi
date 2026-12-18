import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { TokenVerifier, VerifiedToken } from '../auth/token-verifier';
import { FIREBASE_APP } from './firebase-app';

@Injectable()
export class FirebaseTokenVerifier implements TokenVerifier {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  async verify(token: string): Promise<VerifiedToken> {
    const decoded = await getAuth(this.app).verifyIdToken(token, true);
    return {
      uid: decoded.uid,
      email: decoded.email,
      emailVerified: decoded.email_verified === true,
      authTime: decoded.auth_time,
    };
  }
}
