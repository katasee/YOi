import {
  Body,
  ConflictException,
  Controller,
  Get,
  Inject,
  Logger,
  Param,
  Put,
  UnprocessableEntityException,
} from '@nestjs/common';
import { CurrentUser } from '../../auth/current-user.decorator';
import type { VerifiedUser } from '../../auth/token-verifier';
import { BookingPage, parseBookingPage } from './booking-page';
import { refuse } from '../input';
import { normalizeSlug } from '../slug';
import { CLOCK, type Clock } from '../public/clock';
import { PublicPages } from '../public/public-pages';
import { checkSlug, SlugRefusedError } from './check-slug';
import { BOOKING_STORE, type BookingStore } from '../booking-store';

@Controller('booking-page')
export class BookingPageController {
  private readonly logger = new Logger(BookingPageController.name);

  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
    private readonly publicPages: PublicPages,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Put()
  async save(
    @CurrentUser() user: VerifiedUser,
    @Body() body: unknown,
  ): Promise<BookingPage> {
    const page = parseBookingPage(body);

    if (page.isEnabled && !(await this.store.hasOfferedService(user.uid))) {
      throw new UnprocessableEntityException({ code: 'no-offered-service' });
    }
    await this.savePage(user.uid, page);
    this.publicPages.forget(user.uid, page.slug);
    this.logger.log(`Booking page saved: ${user.uid}`);
    return page;
  }

  @Get('slugs/:slug')
  async checkSlug(
    @CurrentUser() { uid }: VerifiedUser,
    @Param('slug') typed: string,
  ): Promise<{ isFree: boolean }> {
    const slug = normalizeSlug(typed) ?? refuse('slug');
    const state = await this.store.loadSlugState(uid, slug);
    const refusal = checkSlug({ ...state, uid, slug, now: this.clock.now() });

    return { isFree: refusal === null };
  }

  private async savePage(uid: string, page: BookingPage): Promise<void> {
    try {
      await this.store.savePage(
        uid,
        { page, now: this.clock.now() },
        checkSlug,
      );
    } catch (error) {
      if (error instanceof SlugRefusedError) {
        throw new ConflictException({ code: error.refusal });
      }
      throw error;
    }
  }
}
