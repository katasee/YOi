import { calendarFile } from '../assets/js/ics.js';

const event = {
  uid: '2026-12-22T09:00:00.000Z-anya@getyoi.app',
  startsAt: '2026-12-22T09:00:00.000Z',
  title: 'Манікюр · Аня',
  location: 'Marszałkowska 10, Warszawa',
  now: new Date('2026-12-21T15:30:05.000Z'),
};

describe('calendarFile', () => {
  it('describes the booking as one event', () => {
    expect(calendarFile(event).split('\r\n')).toEqual([
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//YOi//Booking//EN',
      'BEGIN:VEVENT',
      'UID:2026-12-22T09:00:00.000Z-anya@getyoi.app',
      'DTSTAMP:20261221T153005Z',
      'DTSTART:20261222T090000Z',
      'DTEND:20261222T100000Z',
      'SUMMARY:Манікюр · Аня',
      'LOCATION:Marszałkowska 10\\, Warszawa',
      'END:VEVENT',
      'END:VCALENDAR',
      '',
    ]);
  });

  it('ends an hour later, past midnight too', () => {
    const startsAt = '2026-12-31T23:30:00.000Z';

    expect(calendarFile({ ...event, startsAt })).toContain(
      'DTEND:20270101T003000Z\r\n',
    );
  });

  it('escapes text', () => {
    const title = 'Манікюр, гель; Аня\\\nнове\rще';

    expect(calendarFile({ ...event, title })).toContain(
      'SUMMARY:Манікюр\\, гель\\; Аня\\\\\\nнове\\nще\r\n',
    );
  });

  it('leaves out an empty location', () => {
    expect(calendarFile({ ...event, location: undefined })).not.toContain(
      'LOCATION',
    );
  });
});
