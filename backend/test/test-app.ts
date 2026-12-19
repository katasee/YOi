import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { App } from 'supertest/types';
import { ACCOUNT_STORE } from '../src/account/account-store';
import { AppModule } from '../src/app.module';
import { TOKEN_VERIFIER } from '../src/auth/token-verifier';
import { FIREBASE_APP } from '../src/firebase/firebase-app';
import { FakeAccountStore } from './fake-account-store';
import { FakeTokenVerifier } from './fake-token-verifier';

export interface TestApp {
  app: INestApplication<App>;
  accountStore: FakeAccountStore;
}

export async function createTestApp(): Promise<TestApp> {
  const accountStore = new FakeAccountStore();
  const moduleRef = await Test.createTestingModule({
    imports: [AppModule],
  })
    .overrideProvider(FIREBASE_APP)
    .useValue({})
    .overrideProvider(TOKEN_VERIFIER)
    .useValue(new FakeTokenVerifier())
    .overrideProvider(ACCOUNT_STORE)
    .useValue(accountStore)
    .compile();
  const app = moduleRef.createNestApplication<INestApplication<App>>();
  await app.init();
  return { app, accountStore };
}
