import {
  dayTitle,
  formatPrice,
  formatTime,
  monthTitle,
  weekdayNames,
} from '../assets/js/format.js';

const plain = (text: string) => text.replace(/\s/g, ' ');

describe('format', () => {
  it.each([
    ['uk', 'Грудень 2026'],
    ['pl', 'Grudzień 2026'],
    ['en', 'December 2026'],
  ])('titles the month in %p', (lang, title) => {
    expect(monthTitle('2026-12', lang)).toBe(title);
  });

  it.each([
    ['uk', 'вівторок, 22 грудня'],
    ['en', 'Tuesday, December 22'],
  ])('titles the day in %p on its own date', (lang, title) => {
    expect(dayTitle('2026-12-22', lang)).toBe(title);
  });

  it('names the weekdays from Monday', () => {
    expect(weekdayNames('uk')).toEqual([
      'Пн',
      'Вт',
      'Ср',
      'Чт',
      'Пт',
      'Сб',
      'Нд',
    ]);
    expect(weekdayNames('en')[0]).toBe('Mon');
    expect(weekdayNames('pl')[0]).toBe('Pon');
  });

  it('prints a time as the app does', () => {
    expect(formatTime('09:05', 'uk')).toBe('09:05');
    expect(plain(formatTime('09:05', 'en'))).toBe('9:05 AM');
  });

  it('prints a whole price in the cabinet currency', () => {
    expect(plain(formatPrice(450, 'PLN', 'pl'))).toBe('450 zł');
    expect(plain(formatPrice(1450, 'UAH', 'uk'))).toBe('1 450 ₴');
  });
});
