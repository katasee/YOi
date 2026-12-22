import { zonedInstant } from './local-time';

describe('zonedInstant', () => {
  it.each([
    ['2026-12-22', '10:00', 'Europe/Warsaw', '2026-12-22T09:00:00.000Z'],
    ['2026-07-01', '10:00', 'Europe/Warsaw', '2026-07-01T08:00:00.000Z'],
    ['2026-12-22', '10:00', 'Europe/Kyiv', '2026-12-22T08:00:00.000Z'],
    ['2026-03-29', '03:30', 'Europe/Warsaw', '2026-03-29T01:30:00.000Z'],
  ])('reads %s %s in %s', (date, time, timeZone, expected) => {
    expect(zonedInstant(date, time, timeZone).toISOString()).toBe(expected);
  });
});
