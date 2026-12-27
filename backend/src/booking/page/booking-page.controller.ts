import {
  Body,
  ConflictException,
  Controller,
  Inject,
  Logger,
  Put,
  UnprocessableEntityException,
} from '@nestjs/common';
import { CurrentUser } from '../../auth/current-user.decorator';
import type { VerifiedUser } from '../../auth/token-verifier';
import { BookingPage, parseBookingPage } from './booking-page';
import { CLOCK, type Clock } from '../public/clock';
import { checkSlug, SlugRefusedError } from './check-slug';
import { BOOKING_STORE, type BookingStore } from '../booking-store';

@Controller('booking-page')
export class BookingPageController {
  private readonly logger = new Logger(BookingPageController.name);

  constructor(
    @Inject(BOOKING_STORE) private readonly store: BookingStore,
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
    this.logger.log(`Booking page saved: ${user.uid}`);
    return page;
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
