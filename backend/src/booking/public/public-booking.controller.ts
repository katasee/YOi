import {
  Body,
  ConflictException,
  Controller,
  Get,
  Header,
  Headers,
  HttpStatus,
  Inject,
  Logger,
  NotFoundException,
  Param,
  Post,
  Res,
  UseGuards,
} from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import type { Response } from 'express';
import { Public } from '../../auth/public.decorator';
import { BookingPush } from '../../push/booking-push';
import {
  BookedSlot,
  BOOKING_STORE,
  type BookingStore,
  CompletedBooking,
  FoundPage,
  NewBooking,
} from '../booking-store';
import { normalizeSlug } from '../slug';
import { parseBookingRequest } from './booking-request';
import { BookingRefusedError, checkBooking } from './check-booking';
import { CLOCK, type Clock } from './clock';
import { zonedInstant } from './local-time';
import { offeredDates } from './offered-windows';
import { BookingPage } from '../page/booking-page';
import { closedOffer, openOffer, PageOffer } from './page-offer';
import { PAGE_TEMPLATE, pageLanguage, pageMeta, renderPage } from './page-html';
import { PublicPages } from './public-pages';
import { BOOKING_LIMIT, ClientThrottlerGuard } from './throttling';

export interface BookingConfirmation extends BookedSlot {
  startsAt: string;
}

@Public()
@UseGuards(ClientThrottlerGuard)
@Controller('book')
export class PublicBookingController {
  private readonly logger = new Logger(PublicBookingController.name);

  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
    private readonly pages: PublicPages,
    @Inject(CLOCK) private readonly clock: Clock,
    private readonly push: BookingPush,
  ) {}

  @Get(':slug')
  @Header('Content-Type', 'text/html; charset=utf-8')
  @Header('Cache-Control', 'no-cache')
  async page(
    @Param('slug') slug: string,
    @Headers('accept-language') acceptLanguage: string | undefined,
    @Res({ passthrough: true }) response: Response,
  ): Promise<string> {
    const lang = pageLanguage(acceptLanguage);
    const page = await this.previewPage(slug, response);

    return renderPage(PAGE_TEMPLATE, pageMeta(page, lang));
  }

  @Get(':slug/data')
  async offer(@Param('slug') slug: string): Promise<PageOffer> {
    const { uid, page } = existing(
      await this.lookupPage(slug, (known) => this.pages.find(known)),
    );

    if (!page.isEnabled) {
      return closedOffer(page);
    }
    const now = this.clock.now();
    const dates = offeredDates(now, page.timeZone);
    const offer = await this.pages.offer(uid, dates);
    return openOffer(page, offer, now, dates.from);
  }

  @Post(':slug/bookings')
  @Throttle(BOOKING_LIMIT)
  async book(
    @Param('slug') slug: string,
    @Body() body: unknown,
  ): Promise<BookingConfirmation> {
    const { uid, page } = existing(
      await this.lookupPage(slug, (known) => this.pages.findFresh(known)),
    );
    const request = parseBookingRequest(body);

    if (!page.isEnabled) {
      this.pages.forget(uid, page.slug);
      throw new ConflictException({ code: 'closed' });
    }
    const booking = { request, now: this.clock.now() };
    const { slot, event } = await this.bookSlot(uid, booking, page);
    this.logger.log(`Online booking: ${uid}`);
    void this.push.notify(uid, event);
    const startsAt = zonedInstant(slot.date, slot.time, page.timeZone);
    return { ...slot, startsAt: startsAt.toISOString() };
  }

  private async previewPage(
    slug: string,
    response: Response,
  ): Promise<BookingPage | null> {
    try {
      const found = await this.lookupPage(slug, (known) =>
        this.pages.find(known),
      );

      if (found === null) {
        response.status(HttpStatus.NOT_FOUND);
      }
      return found?.page ?? null;
    } catch (error) {
      this.logger.warn(`Page preview without the master: ${errorName(error)}`);
      return null;
    }
  }

  private async lookupPage(
    raw: string,
    find: (slug: string) => Promise<FoundPage | null>,
  ): Promise<FoundPage | null> {
    const slug = normalizeSlug(raw);
    const found = slug === null ? null : await find(slug);

    return found?.page.slug === slug ? found : null;
  }

  private async bookSlot(
    uid: string,
    booking: NewBooking,
    { slug, timeZone }: BookingPage,
  ): Promise<CompletedBooking> {
    try {
      const completed = await this.store.book(uid, booking, (target) =>
        checkBooking(target, booking.now, timeZone),
      );
      this.pages.forget(uid, slug);
      return completed;
    } catch (error) {
      if (error instanceof BookingRefusedError) {
        this.pages.forget(uid, slug);
        throw new ConflictException({ code: error.refusal });
      }
      throw error;
    }
  }
}

function existing(found: FoundPage | null): FoundPage {
  if (found === null) {
    throw new NotFoundException();
  }
  return found;
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}
