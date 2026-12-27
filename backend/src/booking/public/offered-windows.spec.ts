import { offeredWindows, StoredSlot } from './offered-windows';

const now = new Date('2026-12-21T08:00:00Z');

function slot(
  date: string,
  time: string,
  extra: Partial<StoredSlot> = {},
): StoredSlot {
  return { id: `${date}_${time.replace(':', '')}`, date, time, ...extra };
}

function offeredTimes(slots: StoredSlot[], timeZone: string): string[] {
  return offeredWindows(slots, now, timeZone).map(
    (window) => `${window.date} ${window.time}`,
  );
}

describe('offeredWindows', () => {
  it('offers windows at least two hours ahead in Warsaw', () => {
    const slots = [
      slot('2026-12-21', '11:00'),
      slot('2026-12-21', '10:59'),
      slot('2026-12-20', '18:00'),
    ];

    expect(offeredTimes(slots, 'Europe/Warsaw')).toEqual(['2026-12-21 11:00']);
  });

  it('counts the two hours in Kyiv time', () => {
    const slots = [slot('2026-12-21', '11:59'), slot('2026-12-21', '12:00')];

    expect(offeredTimes(slots, 'Europe/Kyiv')).toEqual(['2026-12-21 12:00']);
  });

  it('offers windows up to 60 days ahead', () => {
    const slots = [slot('2027-02-19', '20:00'), slot('2027-02-20', '09:00')];

    expect(offeredTimes(slots, 'Europe/Warsaw')).toEqual(['2027-02-19 20:00']);
  });

  it('counts the 60 days from the day in the zone of the page', () => {
    const lateEvening = new Date('2026-12-21T23:30:00Z');
    const slots = [slot('2027-02-20', '09:00'), slot('2027-02-21', '09:00')];

    expect(
      offeredWindows(slots, lateEvening, 'Europe/Warsaw').map(
        ({ date }) => date,
      ),
    ).toEqual(['2027-02-20']);
  });

  it('never offers a booked window', () => {
    const slots = [
      slot('2026-12-22', '10:00', { clientId: 'c' }),
      slot('2026-12-22', '11:00', { note: 'мама' }),
    ];

    expect(offeredTimes(slots, 'Europe/Warsaw')).toEqual([]);
  });

  it('sorts windows by date and time', () => {
    const slots = [
      slot('2026-12-24', '09:00'),
      slot('2026-12-22', '15:00'),
      slot('2026-12-22', '12:00'),
    ];

    expect(offeredTimes(slots, 'Europe/Warsaw')).toEqual([
      '2026-12-22 12:00',
      '2026-12-22 15:00',
      '2026-12-24 09:00',
    ]);
  });
});
