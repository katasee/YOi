export interface LocalMoment {
  date: string;
  time: string;
}

export function localNow(now: Date, timeZone: string): LocalMoment {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone,
    hourCycle: 'h23',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  }).formatToParts(now);
  const part = (type: Intl.DateTimeFormatPartTypes) =>
    parts.find((candidate) => candidate.type === type)?.value ?? '';

  return {
    date: `${part('year')}-${part('month')}-${part('day')}`,
    time: `${part('hour')}:${part('minute')}`,
  };
}

export function zonedInstant(
  date: string,
  time: string,
  timeZone: string,
): Date {
  const target = wallClock(date, time);
  let instant = target;

  for (let pass = 0; pass < 2; pass += 1) {
    const local = localNow(new Date(instant), timeZone);
    instant += target - wallClock(local.date, local.time);
  }
  return new Date(instant);
}

function wallClock(date: string, time: string): number {
  const [year, month, day] = date.split('-').map(Number);
  const [hour, minute] = time.split(':').map(Number);

  return Date.UTC(year, month - 1, day, hour, minute);
}
