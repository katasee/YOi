import { LocalMoment, localNow } from './local-time';

export interface StoredSlot {
  id: string;
  date: string;
  time: string;
  clientId?: string;
  note?: string;
}

export interface DateRange {
  from: string;
  to: string;
}

interface OfferedPeriod {
  earliest: string;
  lastDate: string;
}

const LEAD_MINUTES = 120;
const DAYS_AHEAD = 60;

export function offeredDates(now: Date, timeZone: string): DateRange {
  const from = localNow(now, timeZone).date;
  const to = new Date(`${from}T00:00:00Z`);
  to.setUTCDate(to.getUTCDate() + DAYS_AHEAD);

  return { from, to: to.toISOString().slice(0, 10) };
}

export function isOffered(
  slot: StoredSlot,
  now: Date,
  timeZone: string,
): boolean {
  return isWithin(offeredPeriod(now, timeZone), slot);
}

export function offeredWindows(
  slots: StoredSlot[],
  now: Date,
  timeZone: string,
): StoredSlot[] {
  const period = offeredPeriod(now, timeZone);

  return slots
    .filter((slot) => isWithin(period, slot))
    .sort((left, right) => moment(left).localeCompare(moment(right)));
}

function offeredPeriod(now: Date, timeZone: string): OfferedPeriod {
  const earliest = new Date(now.getTime() + LEAD_MINUTES * 60_000);

  return {
    earliest: moment(localNow(earliest, timeZone)),
    lastDate: offeredDates(now, timeZone).to,
  };
}

function isWithin(period: OfferedPeriod, slot: StoredSlot): boolean {
  return (
    slot.clientId === undefined &&
    slot.note === undefined &&
    moment(slot) >= period.earliest &&
    slot.date <= period.lastDate
  );
}

function moment({ date, time }: LocalMoment): string {
  return `${date} ${time}`;
}
