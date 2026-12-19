import { BookingPage } from './page/booking-page';
import { StoredService } from './public/offered-services';
import { StoredSlot } from './public/offered-windows';

export interface FoundPage {
  uid: string;
  page: BookingPage;
}

export interface StoredOffer {
  currency: string;
  services: StoredService[];
  slots: StoredSlot[];
}

export interface BookingStore {
  savePage(uid: string, page: BookingPage): Promise<void>;
  hasOfferedService(uid: string): Promise<boolean>;
  findPage(slug: string): Promise<FoundPage | null>;
  loadOffer(uid: string, fromDate: string): Promise<StoredOffer>;
}

export const BOOKING_STORE = Symbol('BOOKING_STORE');

export class SlugTakenError extends Error {
  constructor() {
    super('Slug taken');
  }
}
