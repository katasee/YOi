import { BookingEvent } from '../booking/booking-event';
import { bookingMessage } from './push-message';

const event: BookingEvent = {
  notificationId: 'n1',
  clientId: 'c1',
  clientName: 'Анна',
  serviceName: 'Манікюр',
  date: '2026-12-28',
  time: '14:00',
};

describe('bookingMessage', () => {
  it.each([
    ['uk', 'Новий запис: Анна', 'Манікюр, 28 грудня о 14:00'],
    ['pl', 'Nowa rezerwacja: Анна', 'Манікюр, 28 grudnia o 14:00'],
    ['en', 'New booking: Анна', 'Манікюр, December 28 at 14:00'],
  ] as const)('speaks %s', (language, title, body) => {
    expect(bookingMessage(event, language)).toMatchObject({ title, body });
  });

  it('carries what the app needs to open the booking, and no more', () => {
    expect(bookingMessage(event, 'uk').booking).toEqual({
      notificationId: 'n1',
      clientId: 'c1',
      date: '2026-12-28',
      time: '14:00',
    });
  });
});
