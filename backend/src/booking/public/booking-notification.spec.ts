import { bookingNotification } from './booking-notification';

const booked = {
  date: '2026-12-22',
  time: '10:00',
  serviceName: 'Манікюр',
  servicePrice: 450,
};
const now = new Date('2026-12-21T08:00:00Z');

describe('bookingNotification', () => {
  it('names the client as the master saved them and expires in 30 days', () => {
    const client = { id: 'c7', name: 'Ольга' };

    expect(bookingNotification(booked, client, 'Оля', now)).toEqual({
      date: '2026-12-22',
      time: '10:00',
      clientId: 'c7',
      clientName: 'Ольга',
      serviceName: 'Манікюр',
      createdAt: now,
      expiresAt: new Date('2027-01-20T08:00:00Z'),
    });
  });

  it.each([undefined, ''])(
    'uses the typed name when the saved one is %p',
    (name) => {
      const client = { id: 'c7', name };

      expect(bookingNotification(booked, client, 'Оля', now).clientName).toBe(
        'Оля',
      );
    },
  );
});
