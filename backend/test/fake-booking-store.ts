import { BookingPage } from '../src/booking/page/booking-page';
import { BookingStore, SlugTakenError } from '../src/booking/booking-store';

export class FakeBookingStore implements BookingStore {
  readonly pages = new Map<string, BookingPage>();
  readonly slugOwners = new Map<string, string>();
  readonly offeredServices = new Set<string>();

  savePage(uid: string, page: BookingPage): Promise<void> {
    const owner = this.slugOwners.get(page.slug);
    if (owner !== undefined && owner !== uid) {
      return Promise.reject(new SlugTakenError());
    }
    const oldSlug = this.pages.get(uid)?.slug;
    if (oldSlug !== undefined) {
      this.slugOwners.delete(oldSlug);
    }
    this.slugOwners.set(page.slug, uid);
    this.pages.set(uid, page);
    return Promise.resolve();
  }

  hasOfferedService(uid: string): Promise<boolean> {
    return Promise.resolve(this.offeredServices.has(uid));
  }
}
