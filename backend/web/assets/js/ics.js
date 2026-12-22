/**
 * @param {{ uid: string, startsAt: string, title: string, location?: string, now: Date }} event
 * @returns {string}
 */
export function calendarFile({ uid, startsAt, title, location, now }) {
  const lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//YOi//Booking//EN',
    'BEGIN:VEVENT',
    `UID:${uid}`,
    `DTSTAMP:${utcStamp(now)}`,
    `DTSTART:${utcStamp(new Date(startsAt))}`,
    `SUMMARY:${escapeText(title)}`,
    ...(location ? [`LOCATION:${escapeText(location)}`] : []),
    'END:VEVENT',
    'END:VCALENDAR',
  ];

  return lines.map((line) => `${line}\r\n`).join('');
}

/**
 * @param {Date} date
 * @returns {string}
 */
function utcStamp(date) {
  return date.toISOString().replace(/[-:]/g, '').replace(/\.\d{3}/, '');
}

/**
 * @param {string} text
 * @returns {string}
 */
function escapeText(text) {
  return text
    .replace(/\\/g, '\\\\')
    .replace(/[,;]/g, (character) => `\\${character}`)
    .replace(/\r\n|\r|\n/g, '\\n');
}
