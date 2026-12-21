import { localNow } from './offered-windows';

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
