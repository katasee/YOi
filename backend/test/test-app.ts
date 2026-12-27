import { INestApplication } from '@nestjs/common';
import { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { App } from 'supertest/types';
import { ACCOUNT_STORE } from '../src/account/account-store';
import { AppModule } from '../src/app.module';
import { TOKEN_VERIFIER } from '../src/auth/token-verifier';
import { BOOKING_STORE } from '../src/booking/booking-store';
import { CLOCK } from '../src/booking/public/clock';
import { configureApp } from '../src/configure-app';
import { DEVICE_STORE } from '../src/devices/device-store';
import { FIREBASE_APP } from '../src/firebase/firebase-app';
import { PUSH_SENDER } from '../src/push/push-sender';
import { FakeAccountStore } from './fake-account-store';
import { FakeBookingStore } from './fake-booking-store';
import { FakeDeviceStore } from './fake-device-store';
import { FakePushSender } from './fake-push-sender';
import { FakeTokenVerifier } from './fake-token-verifier';

export const TEST_NOW = new Date('2026-12-21T08:00:00Z');

export interface TestApp {
  app: INestApplication<App>;
  accountStore: FakeAccountStore;
  bookingStore: FakeBookingStore;
  deviceStore: FakeDeviceStore;
  pushSender: FakePushSender;
}

export async function createTestApp(): Promise<TestApp> {
  const accountStore = new FakeAccountStore();
  const bookingStore = new FakeBookingStore();
  const deviceStore = new FakeDeviceStore();
  const pushSender = new FakePushSender();
  const moduleRef = await Test.createTestingModule({
    imports: [AppModule],
  })
    .overrideProvider(FIREBASE_APP)
    .useValue({})
    .overrideProvider(TOKEN_VERIFIER)
    .useValue(new FakeTokenVerifier())
    .overrideProvider(ACCOUNT_STORE)
    .useValue(accountStore)
    .overrideProvider(BOOKING_STORE)
    .useValue(bookingStore)
    .overrideProvider(DEVICE_STORE)
    .useValue(deviceStore)
    .overrideProvider(PUSH_SENDER)
    .useValue(pushSender)
    .overrideProvider(CLOCK)
    .useValue({ now: () => TEST_NOW })
    .compile();
  const app = moduleRef.createNestApplication<NestExpressApplication>();
  configureApp(app);
  await app.init();
  return {
    app: app,
    accountStore,
    bookingStore,
    deviceStore,
    pushSender,
  };
}
