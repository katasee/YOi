import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { App } from 'supertest/types';
import { AppModule } from '../src/app.module';
import { TOKEN_VERIFIER } from '../src/auth/token-verifier';
import { FIREBASE_APP } from '../src/firebase/firebase-app';
import { FakeTokenVerifier } from './fake-token-verifier';

export async function createTestApp(): Promise<INestApplication<App>> {
  const moduleRef = await Test.createTestingModule({
    imports: [AppModule],
  })
    .overrideProvider(FIREBASE_APP)
    .useValue({})
    .overrideProvider(TOKEN_VERIFIER)
    .useValue(new FakeTokenVerifier())
    .compile();
  const app = moduleRef.createNestApplication<INestApplication<App>>();
  await app.init();
  return app;
}
