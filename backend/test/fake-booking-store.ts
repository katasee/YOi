import { BookingPage } from '../src/booking/page/booking-page';
import {
  BookingStore,
  FoundPage,
  SlugTakenError,
  StoredOffer,
} from '../src/booking/booking-store';
import { StoredService } from '../src/booking/public/offered-services';
import { StoredSlot } from '../src/booking/public/offered-windows';

export class FakeBookingStore implements BookingStore {
  readonly pages = new Map<string, BookingPage>();
  readonly slugOwners = new Map<string, string>();
  readonly offeredServices = new Set<string>();
  readonly currencies = new Map<string, string>();
  readonly services = new Map<string, StoredService[]>();
  readonly slots = new Map<string, StoredSlot[]>();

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

  findPage(slug: string): Promise<FoundPage | null> {
    const uid = this.slugOwners.get(slug);
    const page = uid === undefined ? undefined : this.pages.get(uid);
    return Promise.resolve(
      uid === undefined || page === undefined ? null : { uid, page },
    );
  }

  loadOffer(uid: string, fromDate: string): Promise<StoredOffer> {
    return Promise.resolve({
      currency: this.currencies.get(uid) ?? 'PLN',
      services: this.services.get(uid) ?? [],
      slots: (this.slots.get(uid) ?? []).filter(
        (slot) => slot.date >= fromDate,
      ),
    });
  }
}
