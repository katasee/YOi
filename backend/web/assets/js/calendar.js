/**
 * @typedef {{ date: string, day: number, isPast: boolean, isToday: boolean, isOpen: boolean }} DayCell
 */

/**
 * @param {{ date: string }[]} windows
 * @returns {string[]}
 */
export function windowMonths(windows) {
  return [...new Set(windows.map(({ date }) => date.slice(0, 7)))].sort();
}

/**
 * @param {string} month
 * @param {string} today
 * @param {Set<string>} openDates
 * @returns {(DayCell | null)[]}
 */
export function monthCells(month, today, openDates) {
  const [year, monthIndex] = month.split('-').map(Number);
  const first = new Date(Date.UTC(year, monthIndex - 1, 1));
  const length = new Date(Date.UTC(year, monthIndex, 0)).getUTCDate();
  const blanks = (first.getUTCDay() + 6) % 7;
  const days = Array.from({ length }, (_, index) => {
    const date = `${month}-${String(index + 1).padStart(2, '0')}`;
    const isPast = date < today;

    return {
      date,
      day: index + 1,
      isPast,
      isToday: date === today,
      isOpen: !isPast && openDates.has(date),
    };
  });

  return [...Array.from({ length: blanks }, () => null), ...days];
}

/**
 * @param {string[]} months
 * @param {string} month
 * @param {1 | -1} step
 * @returns {string | null}
 */
export function adjacentMonth(months, month, step) {
  const index = months.indexOf(month);

  return months[index + step] ?? null;
}
