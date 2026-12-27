import { BookingEvent } from '../push/push-message';
import { BookingPage } from './page/booking-page';
import { BookingRequest } from './public/booking-request';
import { BookingTarget, Refusal } from './public/check-booking';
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

export interface NewBooking {
  request: BookingRequest;
  now: Date;
}

export interface BookedSlot {
  date: string;
  time: string;
  serviceName: string;
  servicePrice: number;
}

export interface CompletedBooking {
  slot: BookedSlot;
  event: BookingEvent;
}

export type BookingCheck = (target: BookingTarget) => Refusal | null;

export interface BookingStore {
  savePage(uid: string, page: BookingPage): Promise<void>;
  hasOfferedService(uid: string): Promise<boolean>;
  findPage(slug: string): Promise<FoundPage | null>;
  loadOffer(uid: string, fromDate: string): Promise<StoredOffer>;
  releasePage(uid: string): Promise<void>;
  book(
    uid: string,
    booking: NewBooking,
    check: BookingCheck,
  ): Promise<CompletedBooking>;
}

export const BOOKING_STORE = Symbol('BOOKING_STORE');

export class SlugTakenError extends Error {
  constructor() {
    super('Slug taken');
  }
}
