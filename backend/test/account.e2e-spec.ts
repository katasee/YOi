import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeAccountStore } from './fake-account-store';
import { createTestApp } from './test-app';

describe('DELETE /account', () => {
  let app: INestApplication<App>;
  let accountStore: FakeAccountStore;

  beforeEach(async () => {
    ({ app, accountStore } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  function deleteAccount(token?: string) {
    const call = request(app.getHttpServer()).delete('/account');
    return token === undefined
      ? call
      : call.set('Authorization', `Bearer ${token}`);
  }

  it("deletes the caller's data", async () => {
    await deleteAccount('good').expect(204);

    expect(accountStore.deletedUids).toEqual(['u1']);
  });

  it('answers 204 again on an empty account', async () => {
    await deleteAccount('good').expect(204);
    await deleteAccount('good').expect(204);
  });

  it('refuses a sign-in older than five minutes', async () => {
    await deleteAccount('stale').expect(401);

    expect(accountStore.deletedUids).toEqual([]);
  });

  it('answers 401 without a token', async () => {
    await deleteAccount().expect(401);

    expect(accountStore.deletedUids).toEqual([]);
  });
});
