import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { FakeBookingStore } from './fake-booking-store';
import { FakeDeviceStore } from './fake-device-store';
import { FakePushSender } from './fake-push-sender';
import { createTestApp } from './test-app';

describe('POST /book/:slug/bookings', () => {
  let app: INestApplication<App>;
  let bookingStore: FakeBookingStore;
  let deviceStore: FakeDeviceStore;
  let pushSender: FakePushSender;

  beforeEach(async () => {
    ({ app, bookingStore, deviceStore, pushSender } = await createTestApp());
    bookingStore.slugOwners.set('anya', 'u1');
    bookingStore.pages.set('u1', {
      isEnabled: true,
      slug: 'anya',
      displayName: 'Аня',
      timeZone: 'Europe/Warsaw',
    });
    bookingStore.offeredServices.add('u1');
    bookingStore.services.set('u1', [
      { id: 's1', name: 'Манікюр', price: 450 },
      { id: 's3', name: 'Брови', price: 200, isActive: false },
    ]);
    bookingStore.slots.set('u1', [
      { id: 'free', date: '2026-12-22', time: '10:00' },
      { id: 'booked', date: '2026-12-22', time: '11:00', clientId: 'c1' },
      { id: 'soon', date: '2026-12-21', time: '10:00' },
    ]);
  });

  afterEach(async () => {
    await app.close();
  });

  function book(changes: Record<string, unknown> = {}, slug = 'anya') {
    return request(app.getHttpServer())
      .post(`/book/${slug}/bookings`)
      .send({
        slotId: 'free',
        serviceId: 's1',
        name: 'Оля',
        contact: { network: 'instagram', handle: 'olya' },
        consent: true,
        website: '',
        ...changes,
      });
  }

  function slot(id: string) {
    return bookingStore.slots.get('u1')?.find((stored) => stored.id === id);
  }

  it('books a free window for a new Instagram client', async () => {
    const response = await book().expect(201);

    expect(response.body).toEqual({
      date: '2026-12-22',
      time: '10:00',
      serviceName: 'Манікюр',
      servicePrice: 450,
      startsAt: '2026-12-22T09:00:00.000Z',
    });
    expect(bookingStore.clients.get('u1')).toEqual([
      { id: 'client-1', name: 'Оля', instagram: 'olya' },
    ]);
    expect(slot('free')).toMatchObject({
      clientId: 'client-1',
      serviceId: 's1',
      serviceName: 'Манікюр',
      servicePrice: 450,
      bookedOnline: true,
    });
  });

  it('leaves the master one notification, naming the client as she does', async () => {
    bookingStore.clients.set('u1', [
      { id: 'c7', name: 'Ольга', instagram: 'olya' },
    ]);

    await book().expect(201);
    await book().expect(409);

    expect(bookingStore.notifications.get('u1')).toEqual([
      expect.objectContaining({
        date: '2026-12-22',
        time: '10:00',
        clientId: 'c7',
        clientName: 'Ольга',
        serviceName: 'Манікюр',
      }),
    ]);
  });

  describe("on the master's phone", () => {
    const token = 'a1'.repeat(32);

    beforeEach(() =>
      deviceStore.save('u1', {
        token,
        environment: 'production',
        language: 'uk',
      }),
    );

    it('is announced once, a refused repeat is not', async () => {
      await book().expect(201);
      await book().expect(409);

      expect(pushSender.sent).toEqual([
        {
          token,
          message: {
            title: 'Новий запис: Оля',
            body: 'Манікюр, 22 грудня о 10:00',
            booking: {
              notificationId: 'notification-1',
              clientId: 'client-1',
              date: '2026-12-22',
              time: '10:00',
            },
          },
        },
      ]);
    });

    it('never keeps the client waiting', async () => {
      pushSender.answers.set(token, () => new Promise(() => undefined));

      await book().expect(201);

      expect(pushSender.sent).toHaveLength(1);
    });
  });

  it('finds a returning client by handle', async () => {
    bookingStore.clients.set('u1', [
      { id: 'c7', name: 'Ольга', instagram: 'olya.nails' },
    ]);

    await book({
      contact: { network: 'instagram', handle: '@Olya.Nails' },
    }).expect(201);

    expect(bookingStore.clients.get('u1')).toHaveLength(1);
    expect(slot('free')?.clientId).toBe('c7');
  });

  it('adds messengers to a returning phone client and keeps the name', async () => {
    bookingStore.clients.set('u1', [
      { id: 'c8', name: 'Ольга', phone: '+48600123456', messengers: ['viber'] },
    ]);

    await book({
      contact: { phone: '+48 600 123 456', messengers: ['whatsapp'] },
    }).expect(201);

    expect(bookingStore.clients.get('u1')).toEqual([
      {
        id: 'c8',
        name: 'Ольга',
        phone: '+48600123456',
        messengers: ['viber', 'whatsapp'],
      },
    ]);
    expect(slot('free')?.clientId).toBe('c8');
  });

  it.each([
    ['booked', 'booked'],
    ['less than two hours ahead', 'soon'],
    ['gone', 'deleted'],
  ])('refuses a window that is %s', async (_name, slotId) => {
    const response = await book({ slotId }).expect(409);

    expect(response.body).toMatchObject({ code: 'taken' });
  });

  it('gives a window to the first of two clients', async () => {
    await book().expect(201);

    const response = await book({
      name: 'Марта',
      contact: { network: 'telegram', handle: 'marta' },
    }).expect(409);

    expect(response.body).toMatchObject({ code: 'taken' });
    expect(slot('free')?.clientId).toBe('client-1');
    expect(bookingStore.clients.get('u1')).toHaveLength(1);
  });

  it('refuses a switched-off service', async () => {
    const response = await book({ serviceId: 's3' }).expect(409);

    expect(response.body).toMatchObject({ code: 'service-gone' });
    expect(slot('free')?.clientId).toBeUndefined();
  });

  it('refuses on a page switched off since it was opened', async () => {
    const page = bookingStore.pages.get('u1');
    bookingStore.pages.set('u1', { ...page!, isEnabled: false });

    const response = await book().expect(409);

    expect(response.body).toMatchObject({ code: 'closed' });
  });

  it('answers 404 for an unknown page', async () => {
    await book({}, 'nobody').expect(404);
  });

  it('refuses an invalid field without booking', async () => {
    const response = await book({ name: ' ' }).expect(400);

    expect(response.body).toMatchObject({ code: 'invalid', field: 'name' });
    expect(slot('free')?.clientId).toBeUndefined();
    expect(bookingStore.clients.get('u1')).toBeUndefined();
  });
});
