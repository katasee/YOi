import { Global, Module } from '@nestjs/common';
import { TOKEN_VERIFIER } from '../auth/token-verifier';
import { createFirebaseApp, FIREBASE_APP } from './firebase-app';
import { FirebaseTokenVerifier } from './firebase-token-verifier';

@Global()
@Module({
  providers: [
    { provide: FIREBASE_APP, useFactory: () => createFirebaseApp(process.env) },
    { provide: TOKEN_VERIFIER, useClass: FirebaseTokenVerifier },
  ],
  exports: [FIREBASE_APP, TOKEN_VERIFIER],
})
export class FirebaseModule {}
