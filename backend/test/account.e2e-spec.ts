import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeAccountStore } from './fake-account-store';
import { FakeBookingStore } from './fake-booking-store';
import { FakeDeviceStore } from './fake-device-store';
import { createTestApp, TEST_NOW } from './test-app';

describe('DELETE /account', () => {
  let app: INestApplication<App>;
  let accountStore: FakeAccountStore;
  let bookingStore: FakeBookingStore;
  let deviceStore: FakeDeviceStore;

  beforeEach(async () => {
    ({ app, accountStore, bookingStore, deviceStore } = await createTestApp());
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

  it("holds the caller's booking link for 14 days", async () => {
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });

    await deleteAccount('good').expect(204);

    expect(bookingStore.slugOwners.has('anya')).toBe(false);
    expect([...bookingStore.heldSlugs]).toEqual([
      ['anya', new Date('2027-01-04T08:00:00Z')],
    ]);
    await request(app.getHttpServer()).get('/book/anya/data').expect(404);
  });

  it('stops showing a page that was open a moment ago', async () => {
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });
    const page = () => request(app.getHttpServer()).get('/book/anya/data');
    await page().expect(200);

    await deleteAccount('good').expect(204);

    await page().expect(404);
  });

  it('keeps the first date when the deletion is repeated', async () => {
    const heldUntil = new Date('2026-12-30T08:00:00Z');
    bookingStore.heldSlugs.set('anya', heldUntil);
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });

    await deleteAccount('good').expect(204);

    expect(bookingStore.heldSlugs.get('anya')).toEqual(heldUntil);
  });

  it('deletes the holds that are over', async () => {
    bookingStore.heldSlugs.set('olya', TEST_NOW);

    await deleteAccount('good').expect(204);

    expect(bookingStore.heldSlugs.size).toBe(0);
  });

  it('keeps a link another master holds', async () => {
    bookingStore.slugOwners.set('anya', 'u2');
    bookingStore.pages.set('u1', {
      isEnabled: false,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });

    await deleteAccount('good').expect(204);

    expect(bookingStore.slugOwners.get('anya')).toBe('u2');
  });

  it('keeps the booking link when the sign-in is stale', async () => {
    bookingStore.slugOwners.set('anya', 'u1');

    await deleteAccount('stale').expect(401);

    expect(bookingStore.slugOwners.get('anya')).toBe('u1');
  });

  it("forgets the caller's phones, only with a fresh sign-in", async () => {
    const token = 'a1'.repeat(32);
    await deviceStore.save('u1', {
      token,
      environment: 'production',
      language: 'uk',
    });

    await deleteAccount('stale').expect(401);
    expect(await deviceStore.list('u1')).toHaveLength(1);

    await deleteAccount('good').expect(204);
    expect(await deviceStore.list('u1')).toEqual([]);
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
