import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { ASSET_VERSION } from '../src/asset-version';
import { App } from 'supertest/types';
import { FakeBookingStore } from './fake-booking-store';
import { createTestApp } from './test-app';

describe('GET /book/:slug', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;

  beforeEach(async () => {
    ({ app, bookingStore } = await createTestApp());
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      specialty: 'Манікюр',
      timeZone: 'Europe/Warsaw',
    });
  });

  afterEach(async () => {
    await app.close();
  });

  function page(slug: string) {
    return request(app.getHttpServer())
      .get(`/book/${slug}`)
      .set('Accept-Language', 'uk-UA,uk;q=0.9');
  }

  it('serves the page with the master in its preview', async () => {
    const response = await page('anya')
      .expect(200)
      .expect('Content-Type', /text\/html/);

    expect(response.text).toContain(
      '<meta property="og:title" content="Аня · Манікюр">',
    );
    expect(response.text).toContain('og-uk.png');
    expect(response.text).toContain(`/book/_/${ASSET_VERSION}/js/main.js`);
  });

  it('names the master on a closed page too', async () => {
    bookingStore.pages.get('u1')!.isEnabled = false;

    const response = await page('anya').expect(200);

    expect(response.text).toContain('<title>Аня · Манікюр</title>');
  });

  it('reads the slug in any case', async () => {
    await page('Anya').expect(200);
  });

  it('serves the page without the master when the lookup fails', async () => {
    bookingStore.findPage = () => Promise.reject(new Error('unavailable'));

    const response = await page('anya')
      .expect(200)
      .expect('Content-Type', /text\/html/);

    expect(response.text).toContain('<title>YOi</title>');
  });

  it.each(['nobody', 'old', '_'])('answers a 404 page for %p', async (slug) => {
    bookingStore.slugOwners.set('old', 'u1');

    const response = await page(slug)
      .expect(404)
      .expect('Content-Type', /text\/html/);

    expect(response.text).toContain('<title>YOi</title>');
  });
});
