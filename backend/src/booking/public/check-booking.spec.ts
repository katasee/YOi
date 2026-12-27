import { BookingTarget, checkBooking } from './check-booking';
import { StoredService } from './offered-services';
import { StoredSlot } from './offered-windows';

const now = new Date('2026-12-21T08:00:00Z');

const freeSlot: StoredSlot = { id: 'free', date: '2026-12-22', time: '10:00' };

const offeredService: StoredService = { id: 's1', name: 'Манікюр', price: 450 };

function check(changes: Partial<BookingTarget>): unknown {
  return checkBooking(
    { slot: freeSlot, service: offeredService, ...changes },
    now,
    'Europe/Warsaw',
  );
}

describe('checkBooking', () => {
  it('accepts a free window ahead with an offered service', () => {
    expect(check({})).toBeNull();
  });

  it.each([
    ['gone', null],
    ['booked by a client', { ...freeSlot, clientId: 'c1' }],
    ['booked with a note', { ...freeSlot, note: 'мама' }],
    ['an hour ahead', { ...freeSlot, date: '2026-12-21', time: '10:00' }],
    ['61 days ahead', { ...freeSlot, date: '2027-02-20' }],
  ])('refuses a window that is %s', (_name, slot) => {
    expect(check({ slot })).toBe('taken');
  });

  it.each([
    ['gone', null],
    ['switched off', { ...offeredService, isActive: false }],
  ])('refuses a service that is %s', (_name, service) => {
    expect(check({ service })).toBe('service-gone');
  });

  it('reports a taken window before a gone service', () => {
    expect(check({ slot: null, service: null })).toBe('taken');
  });
});
