import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeBookingStore } from './fake-booking-store';
import { createTestApp, TEST_NOW } from './test-app';

describe('PUT /booking-page', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;

  beforeEach(async () => {
    ({ app, bookingStore } = await createTestApp());
    bookingStore.offeredServices.add('u1');
  });

  afterEach(async () => {
    await app.close();
  });

  function savePage(changes: Record<string, unknown> = {}, token = 'good') {
    return request(app.getHttpServer())
      .put('/booking-page')
      .set('Authorization', `Bearer ${token}`)
      .send({
        isEnabled: true,
        slug: 'Anya.Nails',
        displayName: 'Аня',
        timeZone: 'Europe/Warsaw',
        ...changes,
      });
  }

  it('saves the page and answers with what was saved', async () => {
    const expected = {
      isEnabled: true,
      slug: 'anya.nails',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    };

    const response = await savePage().expect(200);

    expect(response.body).toEqual(expected);
    expect(bookingStore.pages.get('u1')).toEqual(expected);
    expect(bookingStore.slugOwners.get('anya.nails')).toBe('u1');
  });

  it('refuses a different address once one is saved', async () => {
    await savePage().expect(200);

    const response = await savePage({ slug: 'anya' }).expect(409);

    expect(response.body).toMatchObject({ code: 'slug-locked' });
    expect(bookingStore.pages.get('u1')?.slug).toBe('anya.nails');
    expect([...bookingStore.slugOwners]).toEqual([['anya.nails', 'u1']]);
  });

  it('keeps the address when the page is closed and opened again', async () => {
    await savePage().expect(200);
    await savePage({ isEnabled: false }).expect(200);
    await savePage().expect(200);

    expect([...bookingStore.slugOwners]).toEqual([['anya.nails', 'u1']]);
  });

  it("refuses another master's slug", async () => {
    bookingStore.slugOwners.set('anya.nails', 'u2');

    const response = await savePage().expect(409);

    expect(response.body).toMatchObject({ code: 'slug-taken' });
    expect(bookingStore.pages.size).toBe(0);
  });

  it("refuses a deleted master's address while it is held", async () => {
    const heldUntil = new Date(TEST_NOW.getTime() + 1);
    bookingStore.heldSlugs.set('anya.nails', heldUntil);

    const response = await savePage().expect(409);

    expect(response.body).toMatchObject({ code: 'slug-taken' });
    expect(bookingStore.pages.size).toBe(0);
  });

  it('gives a held address out at its date and deletes the holds that are over', async () => {
    const running = new Date(TEST_NOW.getTime() + 1);
    bookingStore.heldSlugs.set('anya.nails', TEST_NOW);
    bookingStore.heldSlugs.set('olya', TEST_NOW);
    bookingStore.heldSlugs.set('ira', running);

    await savePage().expect(200);

    expect(bookingStore.slugOwners.get('anya.nails')).toBe('u1');
    expect([...bookingStore.heldSlugs]).toEqual([['ira', running]]);
  });

  it('refuses to open a page without an offered service', async () => {
    bookingStore.offeredServices.clear();

    const response = await savePage().expect(422);

    expect(response.body).toMatchObject({ code: 'no-offered-service' });
    expect(bookingStore.pages.size).toBe(0);
  });

  it('saves a closed page without an offered service', async () => {
    bookingStore.offeredServices.clear();

    await savePage({ isEnabled: false }).expect(200);
  });

  it('names the field it refuses', async () => {
    const response = await savePage({ slug: 'ab' }).expect(400);

    expect(response.body).toMatchObject({ code: 'invalid', field: 'slug' });
  });

  it('answers 401 without a valid token', async () => {
    await savePage({}, 'nope').expect(401);

    expect(bookingStore.pages.size).toBe(0);
  });
});

describe('GET /booking-page/slugs/:slug', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;

  beforeEach(async () => {
    ({ app, bookingStore } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  function checkSlug(slug: string, token = 'good') {
    return request(app.getHttpServer())
      .get(`/booking-page/slugs/${slug}`)
      .set('Authorization', `Bearer ${token}`);
  }

  it('says that a free address is free and does not claim it', async () => {
    const response = await checkSlug('Anya.Nails').expect(200);

    expect(response.body).toEqual({ isFree: true });
    expect(bookingStore.slugOwners.size).toBe(0);
  });

  it("says only that another master's address is not free", async () => {
    bookingStore.slugOwners.set('anya', 'u2');

    const response = await checkSlug('anya').expect(200);

    expect(response.body).toEqual({ isFree: false });
  });

  it('says that a held address is not free until its date', async () => {
    bookingStore.heldSlugs.set('anya', new Date(TEST_NOW.getTime() + 1));
    bookingStore.heldSlugs.set('olya', TEST_NOW);

    const held = await checkSlug('anya').expect(200);
    const over = await checkSlug('olya').expect(200);

    expect(held.body).toEqual({ isFree: false });
    expect(over.body).toEqual({ isFree: true });
  });

  it('says that only her own address is free once she has one', async () => {
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });

    const own = await checkSlug('anya').expect(200);
    const other = await checkSlug('olya').expect(200);

    expect(own.body).toEqual({ isFree: true });
    expect(other.body).toEqual({ isFree: false });
  });

  it('refuses an address no page can have', async () => {
    const response = await checkSlug('ab').expect(400);

    expect(response.body).toMatchObject({ code: 'invalid', field: 'slug' });
  });

  it('answers 401 without a valid token', async () => {
    await checkSlug('anya', 'nope').expect(401);
  });
});
