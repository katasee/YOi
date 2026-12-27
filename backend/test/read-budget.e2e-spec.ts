import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { DAILY_READS, ReadBudget } from '../src/booking/public/read-budget';
import { FakeBookingStore } from './fake-booking-store';
import { createTestApp } from './test-app';

describe('The daily read budget of the public pages', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;
  let budget: ReadBudget;

  const page = {
    isEnabled: true,
    slug: 'anya',
    displayName: 'Аня',
    timeZone: 'Europe/Warsaw',
  };

  beforeEach(async () => {
    ({ app, bookingStore } = await createTestApp());
    budget = app.get(ReadBudget);
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', page);
    bookingStore.offeredServices.add('u1');
    bookingStore.services.set('u1', [
      { id: 's1', name: 'Манікюр', price: 450 },
      { id: 's2', name: 'Педикюр', price: 500 },
    ]);
    bookingStore.slots.set('u1', [
      { id: 'free', date: '2026-12-22', time: '10:00' },
      { id: 'later', date: '2026-12-22', time: '11:00' },
      { id: 'booked', date: '2026-12-22', time: '12:00', clientId: 'c1' },
    ]);
  });

  afterEach(async () => {
    await app.close();
  });

  function get(path: string) {
    return request(app.getHttpServer()).get(path);
  }

  function book() {
    return request(app.getHttpServer())
      .post('/book/anya/bookings')
      .send({
        slotId: 'free',
        serviceId: 's1',
        name: 'Оля',
        contact: { network: 'instagram', handle: 'olya' },
        consent: true,
        website: '',
      });
  }

  function spentBy(spend: jest.SpyInstance<void, [number]>): number {
    return spend.mock.calls.reduce((total, [reads]) => total + reads, 0);
  }

  it('counts every document a page reads, and a kept page as nothing', async () => {
    const spend = jest.spyOn(budget, 'spend');

    await get('/book/anya/data').expect(200);
    expect(spentBy(spend)).toBe(2 + 1 + 2 + 3);

    await get('/book/anya/data').expect(200);
    expect(spentBy(spend)).toBe(8);
  });

  it('counts an empty query as one read, as Firestore does', async () => {
    bookingStore.services.clear();
    bookingStore.slots.clear();
    const spend = jest.spyOn(budget, 'spend');

    await get('/book/anya/data').expect(200);

    expect(spentBy(spend)).toBe(2 + 1 + 1 + 1);
  });

  it('counts an address nobody has', async () => {
    const spend = jest.spyOn(budget, 'spend');

    await get('/book/nobody/data').expect(404);

    expect(spentBy(spend)).toBe(1);
  });

  it('counts a booking', async () => {
    const spend = jest.spyOn(budget, 'spend');

    await book().expect(201);

    expect(spentBy(spend)).toBe(2 + 4);
  });

  it('stops pages and bookings once it is spent', async () => {
    budget.spend(DAILY_READS);

    await get('/book/anya/data').expect(503);
    await book().expect(503);

    expect(bookingStore.clients.size).toBe(0);
    const html = await get('/book/anya').expect(200);
    expect(html.text).toContain('<title>YOi</title>');
  });

  it('does not read the windows of a kept page once it is spent', async () => {
    await get('/book/anya').expect(200);
    budget.spend(DAILY_READS);

    await get('/book/anya/data').expect(503);
  });

  it('still shows a page it has kept', async () => {
    await get('/book/anya/data').expect(200);
    budget.spend(DAILY_READS);

    await get('/book/anya/data').expect(200);
  });

  it('never stops the master', async () => {
    budget.spend(DAILY_READS);

    await request(app.getHttpServer())
      .put('/booking-page')
      .set('Authorization', 'Bearer good')
      .send(page)
      .expect(200);
  });
});
