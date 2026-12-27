import {
  Controller,
  Delete,
  HttpCode,
  Inject,
  Logger,
  UseGuards,
} from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import type { VerifiedUser } from '../auth/token-verifier';
import { BOOKING_STORE, type BookingStore } from '../booking/booking-store';
import { CLOCK, type Clock } from '../booking/public/clock';
import { DEVICE_STORE, type DeviceStore } from '../devices/device-store';
import { ACCOUNT_STORE, type AccountStore } from './account-store';
import { RecentSignInGuard } from './recent-sign-in.guard';

@Controller('account')
export class AccountController {
  private readonly logger = new Logger(AccountController.name);

  constructor(
    @Inject(ACCOUNT_STORE) private readonly store: AccountStore,
    @Inject(BOOKING_STORE) private readonly bookingStore: BookingStore,
    @Inject(DEVICE_STORE) private readonly deviceStore: DeviceStore,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Delete()
  @HttpCode(204)
  @UseGuards(RecentSignInGuard)
  async delete(@CurrentUser() user: VerifiedUser): Promise<void> {
    await this.bookingStore.releasePage(user.uid, this.clock.now());
    await this.store.deleteUserData(user.uid);
    await this.deviceStore.removeAll(user.uid);
    this.logger.log(`Account data deleted: ${user.uid}`);
  }
}
