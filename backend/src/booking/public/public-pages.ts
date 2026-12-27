import { Inject, Injectable } from '@nestjs/common';
import {
  BOOKING_STORE,
  type BookingStore,
  FoundPage,
  StoredOffer,
} from '../booking-store';
import { CLOCK, type Clock } from './clock';
import { DateRange } from './offered-windows';
import { TimedCache } from './timed-cache';

const LIFETIME_MS = 5 * 60_000;

@Injectable()
export class PublicPages {
  private readonly pages = new TimedCache<FoundPage | null>(LIFETIME_MS);
  private readonly offers = new TimedCache<StoredOffer>(LIFETIME_MS);

  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async find(slug: string): Promise<FoundPage | null> {
    const found = await this.pages.get(slug, this.clock.now(), () =>
      this.store.findPage(slug),
    );

    if (found === null) {
      this.pages.delete(slug);
    }
    return found;
  }

  findFresh(slug: string): Promise<FoundPage | null> {
    return this.store.findPage(slug);
  }

  offer(uid: string, dates: DateRange): Promise<StoredOffer> {
    return this.offers.get(uid, this.clock.now(), () =>
      this.store.loadOffer(uid, dates),
    );
  }

  forget(uid: string, slug: string): void {
    this.pages.delete(slug);
    this.offers.delete(uid);
  }
}
