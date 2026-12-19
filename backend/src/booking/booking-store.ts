import { BookingPage } from './page/booking-page';

export interface BookingStore {
  savePage(uid: string, page: BookingPage): Promise<void>;
  hasOfferedService(uid: string): Promise<boolean>;
}

export const BOOKING_STORE = Symbol('BOOKING_STORE');

export class SlugTakenError extends Error {
  constructor() {
    super('Slug taken');
  }
}
