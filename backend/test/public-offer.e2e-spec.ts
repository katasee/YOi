import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeBookingStore } from './fake-booking-store';
import { createTestApp } from './test-app';

describe('GET /book/:slug/data', () => {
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
      socials: { instagram: 'anya' },
      timeZone: 'Europe/Warsaw',
    });
    bookingStore.currencies.set('u1', 'EUR');
    bookingStore.services.set('u1', [
      { id: 's2', name: 'Педикюр', price: 500, position: 1 },
      { id: 's1', name: 'Манікюр', price: 450, position: 0, emoji: '💅' },
      { id: 's3', name: 'Брови', price: 200, isActive: false },
    ]);
    bookingStore.slots.set('u1', [
      { id: 'free', date: '2026-12-22', time: '10:00' },
      { id: 'booked', date: '2026-12-22', time: '11:00', clientId: 'c1' },
      { id: 'soon', date: '2026-12-21', time: '10:00' },
      { id: 'yesterday', date: '2026-12-20', time: '18:00' },
    ]);
  });

  afterEach(async () => {
    await app.close();
  });

  function offer(slug: string) {
    return request(app.getHttpServer()).get(`/book/${slug}/data`);
  }

  it('shows an open page without a token', async () => {
    const response = await offer('anya').expect(200);

    expect(response.body).toEqual({
      status: 'open',
      master: {
        displayName: 'Аня',
        specialty: 'Манікюр',
        socials: { instagram: 'anya' },
      },
      currency: 'EUR',
      services: [
        { id: 's1', name: 'Манікюр', price: 450, emoji: '💅' },
        { id: 's2', name: 'Педикюр', price: 500 },
      ],
      windows: [{ id: 'free', date: '2026-12-22', time: '10:00' }],
      today: '2026-12-21',
    });
  });

  it('reads only the days it can offer', async () => {
    const loadOffer = jest.spyOn(bookingStore, 'loadOffer');

    await offer('anya').expect(200);

    expect(loadOffer.mock.calls).toEqual([
      ['u1', { from: '2026-12-21', to: '2027-02-19' }],
    ]);
  });

  it('reads the slug in any case', async () => {
    await offer('Anya').expect(200);
  });

  it('falls back to PLN', async () => {
    bookingStore.currencies.clear();

    const response = await offer('anya').expect(200);

    expect(response.body).toMatchObject({ currency: 'PLN' });
  });

  it('shows a closed page without services or windows', async () => {
    bookingStore.pages.get('u1')!.isEnabled = false;

    const response = await offer('anya').expect(200);

    expect(response.body).toEqual({
      status: 'closed',
      master: {
        displayName: 'Аня',
        specialty: 'Манікюр',
        socials: { instagram: 'anya' },
      },
    });
  });

  it('closes a page whose services are all switched off', async () => {
    bookingStore.services.set('u1', [
      { id: 's3', name: 'Брови', price: 200, isActive: false },
    ]);

    const response = await offer('anya').expect(200);

    expect(response.body).toMatchObject({ status: 'closed' });
    expect(response.body).not.toHaveProperty('windows');
  });

  it('answers 404 for a slug the master no longer uses', async () => {
    bookingStore.slugOwners.set('old', 'u1');

    await offer('old').expect(404);
  });

  it.each(['olena', 'ad'])('answers 404 for the slug %p', async (slug) => {
    await offer(slug).expect(404);
  });
});
