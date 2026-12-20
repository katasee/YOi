import { Module } from '@nestjs/common';
import { BookingModule } from '../booking/booking.module';
import { AccountController } from './account.controller';
import { ACCOUNT_STORE } from './account-store';
import { FirestoreAccountStore } from './firestore-account-store';

@Module({
  imports: [BookingModule],
  controllers: [AccountController],
  providers: [{ provide: ACCOUNT_STORE, useClass: FirestoreAccountStore }],
})
export class AccountModule {}
