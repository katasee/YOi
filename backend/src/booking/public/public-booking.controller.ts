import {
  Body,
  ConflictException,
  Controller,
  Get,
  Inject,
  Logger,
  NotFoundException,
  Param,
  Post,
  UseGuards,
} from '@nestjs/common';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import { Public } from '../../auth/public.decorator';
import {
  BookedSlot,
  BOOKING_STORE,
  type BookingStore,
  FoundPage,
  NewBooking,
} from '../booking-store';
import { normalizeSlug } from '../slug';
import { parseBookingRequest } from './booking-request';
import { BookingRefusedError, checkBooking } from './check-booking';
import { CLOCK, type Clock } from './clock';
import { localNow } from './offered-windows';
import { closedOffer, openOffer, PageOffer } from './page-offer';
import { BOOKING_LIMIT } from './throttling';

@Public()
@UseGuards(ThrottlerGuard)
@Controller('book')
export class PublicBookingController {
  private readonly logger = new Logger(PublicBookingController.name);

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

  @Post(':slug/bookings')
  @Throttle(BOOKING_LIMIT)
  async book(
    @Param('slug') slug: string,
    @Body() body: unknown,
  ): Promise<BookedSlot> {
    const { uid, page } = await this.findPage(slug);
    const request = parseBookingRequest(body);

    if (!page.isEnabled || !(await this.store.hasOfferedService(uid))) {
      throw new ConflictException({ code: 'closed' });
    }
    const booking = { request, now: this.clock.now() };
    const booked = await this.bookSlot(uid, booking, page.timeZone);
    this.logger.log(`Online booking: ${uid}`);
    return booked;
  }

  private async findPage(raw: string): Promise<FoundPage> {
    const slug = normalizeSlug(raw);
    const found = slug === null ? null : await this.store.findPage(slug);

    if (found === null || found.page.slug !== slug) {
      throw new NotFoundException();
    }
    return found;
  }

  private async bookSlot(
    uid: string,
    booking: NewBooking,
    timeZone: string,
  ): Promise<BookedSlot> {
    try {
      return await this.store.book(uid, booking, (target) =>
        checkBooking(target, booking.now, timeZone),
      );
    } catch (error) {
      if (error instanceof BookingRefusedError) {
        throw new ConflictException({ code: error.refusal });
      }
      throw error;
    }
  }
}
