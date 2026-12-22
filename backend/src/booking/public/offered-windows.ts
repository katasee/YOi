import { LocalMoment, localNow } from './local-time';

export interface StoredSlot {
  id: string;
  date: string;
  time: string;
  clientId?: string;
  note?: string;
}

export const LEAD_MINUTES = 120;

export function isOffered(
  slot: StoredSlot,
  now: Date,
  timeZone: string,
): boolean {
  const earliest = localNow(
    new Date(now.getTime() + LEAD_MINUTES * 60_000),
    timeZone,
  );

  return (
    slot.clientId === undefined &&
    slot.note === undefined &&
    moment(slot) >= moment(earliest)
  );
}

export function offeredWindows(
  slots: StoredSlot[],
  now: Date,
  timeZone: string,
): StoredSlot[] {
  return slots
    .filter((slot) => isOffered(slot, now, timeZone))
    .sort((left, right) => moment(left).localeCompare(moment(right)));
}

function moment({ date, time }: LocalMoment): string {
  return `${date} ${time}`;
}
