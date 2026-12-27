import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeBookingStore } from './fake-booking-store';
import { createTestApp } from './test-app';

describe('Keeping a public page in memory', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;

  const page = {
    isEnabled: true,
    slug: 'anya',
    displayName: 'Аня',
    timeZone: 'Europe/Warsaw',
  };

  beforeEach(async () => {
    ({ app, bookingStore } = await createTestApp());
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', page);
    bookingStore.offeredServices.add('u1');
    bookingStore.services.set('u1', [
      { id: 's1', name: 'Манікюр', price: 450 },
    ]);
    bookingStore.slots.set('u1', [
      { id: 'first', date: '2026-12-22', time: '10:00' },
      { id: 'second', date: '2026-12-22', time: '12:00' },
    ]);
  });

  afterEach(async () => {
    await app.close();
  });

  function offer() {
    return request(app.getHttpServer()).get('/book/anya/data');
  }

  async function windowIds(): Promise<string[]> {
    const response = await offer().expect(200);
    const { windows } = response.body as { windows: { id: string }[] };
    return windows.map(({ id }) => id);
  }

  function book(slotId: string) {
    return request(app.getHttpServer())
      .post('/book/anya/bookings')
      .send({
        slotId,
        serviceId: 's1',
        name: 'Оля',
        contact: { network: 'instagram', handle: 'olya' },
        consent: true,
        website: '',
      });
  }

  it('reads Firestore once for the page and its repeats', async () => {
    const findPage = jest.spyOn(bookingStore, 'findPage');
    const loadOffer = jest.spyOn(bookingStore, 'loadOffer');

    await request(app.getHttpServer()).get('/book/anya').expect(200);
    await offer().expect(200);
    await offer().expect(200);

    expect(findPage).toHaveBeenCalledTimes(1);
    expect(loadOffer).toHaveBeenCalledTimes(1);
  });

  it('stops showing a window once it is booked', async () => {
    expect(await windowIds()).toEqual(['first', 'second']);

    await book('first').expect(201);

    expect(await windowIds()).toEqual(['second']);
  });

  it('does not read the windows again after a booking', async () => {
    const loadOffer = jest.spyOn(bookingStore, 'loadOffer');
    await windowIds();

    await book('first').expect(201);
    await windowIds();

    expect(loadOffer).toHaveBeenCalledTimes(1);
  });

  it('shows fresh windows after a refusal', async () => {
    await windowIds();
    bookingStore.slots.get('u1')![0].clientId = 'c1';

    await book('first').expect(409);

    expect(await windowIds()).toEqual(['second']);
  });

  it('refuses a booking on a page closed since it was kept', async () => {
    await windowIds();
    bookingStore.pages.set('u1', { ...page, isEnabled: false });

    const response = await book('first').expect(409);

    expect(response.body).toMatchObject({ code: 'closed' });
    expect((await offer()).body).toMatchObject({ status: 'closed' });
  });

  it('shows what the master saved at once', async () => {
    await offer().expect(200);

    await request(app.getHttpServer())
      .put('/booking-page')
      .set('Authorization', 'Bearer good')
      .send({ ...page, displayName: 'Анна' })
      .expect(200);

    expect((await offer()).body).toMatchObject({
      master: { displayName: 'Анна' },
    });
  });

  it('does not remember that an address was free', async () => {
    bookingStore.slugOwners.delete('anya');
    await offer().expect(404);

    bookingStore.slugOwners.set('anya', 'u1');

    await offer().expect(200);
  });
});
