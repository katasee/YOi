import { StoredService } from './offered-services';
import { isOffered, StoredSlot } from './offered-windows';

export type Refusal = 'taken' | 'service-gone';

export interface BookingTarget {
  slot: StoredSlot | null;
  service: StoredService | null;
}

export function checkBooking(
  target: BookingTarget,
  now: Date,
  timeZone: string,
): Refusal | null {
  const { slot, service } = target;

  if (slot === null || !isOffered(slot, now, timeZone)) {
    return 'taken';
  }
  if (service === null || service.isActive === false) {
    return 'service-gone';
  }
  return null;
}

export class BookingRefusedError extends Error {
  constructor(readonly refusal: Refusal) {
    super(`Booking refused: ${refusal}`);
  }
}
