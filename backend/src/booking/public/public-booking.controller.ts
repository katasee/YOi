import {
  Controller,
  Get,
  Inject,
  NotFoundException,
  Param,
} from '@nestjs/common';
import { Public } from '../../auth/public.decorator';
import { BOOKING_STORE, type BookingStore, FoundPage } from '../booking-store';
import { normalizeSlug } from '../slug';
import { CLOCK, type Clock } from './clock';
import { localNow } from './offered-windows';
import { closedOffer, openOffer, PageOffer } from './page-offer';

@Public()
@Controller('book')
export class PublicBookingController {
  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Get(':slug/data')
  async offer(@Param('slug') slug: string): Promise<PageOffer> {
    const { uid, page } = await this.findPage(slug);

    if (!page.isEnabled) {
      return closedOffer(page);
    }
    const now = this.clock.now();
    const today = localNow(now, page.timeZone).date;
    const offer = await this.store.loadOffer(uid, today);
    return openOffer(page, offer, now);
  }

  private async findPage(raw: string): Promise<FoundPage> {
    const slug = normalizeSlug(raw);
    const found = slug === null ? null : await this.store.findPage(slug);

    if (found === null || found.page.slug !== slug) {
      throw new NotFoundException();
    }
    return found;
  }
}
