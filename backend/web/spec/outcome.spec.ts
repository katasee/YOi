import { bookingOutcome } from '../assets/js/outcome.js';

const booked = {
  date: '2026-12-22',
  time: '10:00',
  serviceName: 'Манікюр',
  servicePrice: 450,
  startsAt: '2026-12-22T09:00:00.000Z',
};

describe('bookingOutcome', () => {
  it.each([
    [201, booked, { kind: 'booked', booked }],
    [201, null, { kind: 'maybeBooked' }],
    [201, { ...booked, startsAt: 1 }, { kind: 'maybeBooked' }],
    [409, { code: 'taken' }, { kind: 'taken' }],
    [409, { code: 'service-gone' }, { kind: 'serviceGone' }],
    [409, { code: 'closed' }, { kind: 'closed' }],
    [409, {}, { kind: 'taken' }],
    [404, {}, { kind: 'notFound' }],
    [
      400,
      { code: 'invalid', field: 'contact' },
      { kind: 'invalid', field: 'contact' },
    ],
    [400, { code: 'invalid', field: 'website' }, { kind: 'failed' }],
    [429, {}, { kind: 'tooMany' }],
    [500, {}, { kind: 'failed' }],
    [0, null, { kind: 'failed' }],
  ])('reads %p %p', (status, body, expected) => {
    expect(bookingOutcome(status, body)).toEqual(expected);
  });
});
