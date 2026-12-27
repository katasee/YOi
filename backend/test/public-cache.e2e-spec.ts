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

  function book(slotId: string, serviceId = 's1') {
    return request(app.getHttpServer())
      .post('/book/anya/bookings')
      .send({
        slotId,
        serviceId,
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

  it('shows fresh services after a refusal', async () => {
    bookingStore.services
      .get('u1')!
      .push({ id: 's2', name: 'Брови', price: 200 });
    await windowIds();
    bookingStore.services.set('u1', [
      { id: 's1', name: 'Манікюр', price: 450 },
      { id: 's2', name: 'Брови', price: 200, isActive: false },
    ]);

    await book('first', 's2').expect(409);

    const { services } = (await offer()).body as { services: unknown[] };
    expect(services).toHaveLength(1);
  });

  it.each([
    ['window', 'nowhere', 's1'],
    ['booked window', 'booked', 's1'],
    ['service', 'first', 'nothing'],
  ])(
    'is not made to read again by a made-up %s',
    async (_name, slot, service) => {
      bookingStore.slots.get('u1')!.push({
        id: 'booked',
        date: '2026-12-22',
        time: '14:00',
        clientId: 'c1',
      });
      const loadOffer = jest.spyOn(bookingStore, 'loadOffer');
      await windowIds();

      await book(slot, service).expect(409);
      await windowIds();

      expect(loadOffer).toHaveBeenCalledTimes(1);
    },
  );

  it('reads again when it is not known whether a booking was saved', async () => {
    const loadOffer = jest.spyOn(bookingStore, 'loadOffer');
    await windowIds();
    jest.spyOn(bookingStore, 'book').mockRejectedValueOnce(new Error('lost'));

    await book('first').expect(500);
    await windowIds();

    expect(loadOffer).toHaveBeenCalledTimes(2);
  });

  it('stops showing a page a booking did not find', async () => {
    await offer().expect(200);
    bookingStore.slugOwners.delete('anya');

    await book('first').expect(404);

    await offer().expect(404);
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
