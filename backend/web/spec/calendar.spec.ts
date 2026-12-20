import {
  adjacentMonth,
  monthCells,
  windowMonths,
} from '../assets/js/calendar.js';

describe('monthCells', () => {
  const cells = monthCells('2026-12', '2026-12-21', new Set(['2026-12-22']));
  const day = (date: string) => cells.find((cell) => cell?.date === date);

  it('starts on Monday with a blank before Tuesday the 1st', () => {
    expect(cells).toHaveLength(1 + 31);
    expect(cells[0]).toBeNull();
    expect(cells[1]).toMatchObject({ date: '2026-12-01', day: 1 });
  });

  it('marks today, past days and days with a window', () => {
    expect(day('2026-12-20')).toMatchObject({ isPast: true, isOpen: false });
    expect(day('2026-12-21')).toMatchObject({ isToday: true, isPast: false });
    expect(day('2026-12-22')).toMatchObject({ isOpen: true, isToday: false });
    expect(day('2026-12-23')).toMatchObject({ isOpen: false, isPast: false });
  });

  it('never opens a past day', () => {
    const late = monthCells('2026-12', '2026-12-23', new Set(['2026-12-22']));

    expect(late.find((cell) => cell?.date === '2026-12-22')).toMatchObject({
      isPast: true,
      isOpen: false,
    });
  });

  it('starts a month that begins on Monday without blanks', () => {
    expect(monthCells('2027-02', '2026-12-21', new Set())[0]).toMatchObject({
      date: '2027-02-01',
    });
    expect(monthCells('2027-02', '2026-12-21', new Set())).toHaveLength(28);
  });
});

describe('windowMonths', () => {
  it('lists the months with windows once, in order', () => {
    const windows = [
      { date: '2027-02-03' },
      { date: '2026-12-22' },
      { date: '2026-12-30' },
    ];

    expect(windowMonths(windows)).toEqual(['2026-12', '2027-02']);
  });
});

describe('adjacentMonth', () => {
  const months = ['2026-12', '2027-02'];

  it('skips a month without windows', () => {
    expect(adjacentMonth(months, '2026-12', 1)).toBe('2027-02');
    expect(adjacentMonth(months, '2027-02', -1)).toBe('2026-12');
  });

  it('has nothing before the first or after the last month', () => {
    expect(adjacentMonth(months, '2026-12', -1)).toBeNull();
    expect(adjacentMonth(months, '2027-02', 1)).toBeNull();
  });
});
