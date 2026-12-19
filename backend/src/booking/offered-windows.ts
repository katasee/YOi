export interface StoredSlot {
  id: string;
  date: string;
  time: string;
  clientId?: string;
  note?: string;
}

export interface LocalMoment {
  date: string;
  time: string;
}

export const LEAD_MINUTES = 120;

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
