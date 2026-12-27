import { Inject, Injectable } from '@nestjs/common';
import {
  BOOKING_STORE,
  type BookingCheck,
  type BookingStore,
  CompletedBooking,
  FoundPage,
  NewBooking,
  StoredOffer,
} from '../booking-store';
import { BookingRequest } from './booking-request';
import { BookingRefusedError } from './check-booking';
import { CLOCK, type Clock } from './clock';
import { DateRange } from './offered-windows';
import { ReadBudget } from './read-budget';
import { TimedCache } from './timed-cache';

const LIFETIME_MS = 5 * 60_000;
const BOOKING_READS = 4;

@Injectable()
export class PublicPages {
  private readonly pages = new TimedCache<FoundPage | null>(LIFETIME_MS);
  private readonly offers = new TimedCache<StoredOffer>(LIFETIME_MS);

  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
    private readonly budget: ReadBudget,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  find(slug: string): Promise<FoundPage | null> {
    return this.pages.get(slug, this.clock.now(), () => this.findFresh(slug));
  }

  async findFresh(slug: string): Promise<FoundPage | null> {
    this.budget.check();
    const found = await this.store.findPage(slug);
    this.budget.spend(found === null ? 1 : 2);

    if (found === null) {
      this.pages.delete(slug);
    }
    return found;
  }

  offer(uid: string, dates: DateRange): Promise<StoredOffer> {
    return this.offers.get(uid, this.clock.now(), () =>
      this.loadOffer(uid, dates),
    );
  }

  async book(
    { uid, page }: FoundPage,
    booking: NewBooking,
    check: BookingCheck,
  ): Promise<CompletedBooking> {
    this.budget.spend(BOOKING_READS);

    try {
      const completed = await this.store.book(uid, booking, check);
      this.offers.update(uid, withoutSlot(booking.request.slotId));
      return completed;
    } catch (error) {
      if (error instanceof BookingRefusedError) {
        await this.offers.deleteIf(uid, isAllowed(booking.request, check));
      } else {
        this.forget(uid, page.slug);
      }
      throw error;
    }
  }

  forget(uid: string, slug: string): void {
    this.pages.delete(slug);
    this.offers.delete(uid);
  }

  private async loadOffer(uid: string, dates: DateRange): Promise<StoredOffer> {
    this.budget.check();
    const offer = await this.store.loadOffer(uid, dates);
    this.budget.spend(
      1 + queryReads(offer.services.length) + queryReads(offer.slots.length),
    );
    return offer;
  }
}

function isAllowed(
  { slotId, serviceId }: BookingRequest,
  check: BookingCheck,
): (offer: StoredOffer) => boolean {
  return ({ slots, services }) =>
    check({
      slot: slots.find(({ id }) => id === slotId) ?? null,
      service: services.find(({ id }) => id === serviceId) ?? null,
    }) === null;
}

function withoutSlot(id: string): (offer: StoredOffer) => StoredOffer {
  return (offer) => ({
    ...offer,
    slots: offer.slots.filter((slot) => slot.id !== id),
  });
}

function queryReads(documents: number): number {
  return Math.max(1, documents);
}
