/**
 * @template {{ time: string }} Window
 * @param {Window[]} windows
 * @returns {{ part: 'morning' | 'day' | 'evening', windows: Window[] }[]}
 */
export function dayParts(windows) {
  const sorted = [...windows].sort((left, right) =>
    left.time.localeCompare(right.time),
  );
  /** @type {{ part: 'morning' | 'day' | 'evening', windows: Window[] }[]} */
  const parts = [
    { part: 'morning', windows: sorted.filter(({ time }) => time < '12:00') },
    {
      part: 'day',
      windows: sorted.filter(({ time }) => time >= '12:00' && time < '17:00'),
    },
    { part: 'evening', windows: sorted.filter(({ time }) => time >= '17:00') },
  ];

  return parts.filter(({ windows }) => windows.length > 0);
}
