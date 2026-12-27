import { BookingEvent } from './booking-event';
import { BookingPage } from './page/booking-page';
import { SlugCheck, SlugState } from './page/check-slug';
import { BookingRequest } from './public/booking-request';
import { BookingTarget, Refusal } from './public/check-booking';
import { StoredService } from './public/offered-services';
import { DateRange, StoredSlot } from './public/offered-windows';

export interface FoundPage {
  uid: string;
  page: BookingPage;
}

export interface StoredOffer {
  currency: string;
  services: StoredService[];
  slots: StoredSlot[];
}

export interface PageSave {
  page: BookingPage;
  now: Date;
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
  savePage(uid: string, save: PageSave, check: SlugCheck): Promise<void>;
  loadSlugState(uid: string, slug: string): Promise<SlugState>;
  hasOfferedService(uid: string): Promise<boolean>;
  findPage(slug: string): Promise<FoundPage | null>;
  loadOffer(uid: string, dates: DateRange): Promise<StoredOffer>;
  releasePage(uid: string, now: Date): Promise<string | null>;
  book(
    uid: string,
    booking: NewBooking,
    check: BookingCheck,
  ): Promise<CompletedBooking>;
}

export const BOOKING_STORE = Symbol('BOOKING_STORE');
