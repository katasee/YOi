import { Module } from '@nestjs/common';
import { ThrottlerModule } from '@nestjs/throttler';
import { PushModule } from '../push/push.module';
import { BOOKING_STORE } from './booking-store';
import { FirestoreBookingStore } from './firestore-booking-store';
import { BookingPageController } from './page/booking-page.controller';
import { CLOCK, systemClock } from './public/clock';
import { PublicBookingController } from './public/public-booking.controller';
import { PublicPages } from './public/public-pages';
import { ReadBudget } from './public/read-budget';
import {
  PROXY_SECRET,
  proxySecret,
  THROTTLER_OPTIONS,
} from './public/throttling';

@Module({
  imports: [PushModule, ThrottlerModule.forRoot(THROTTLER_OPTIONS)],
  controllers: [BookingPageController, PublicBookingController],
  providers: [
    PublicPages,
    ReadBudget,
    { provide: BOOKING_STORE, useClass: FirestoreBookingStore },
    { provide: CLOCK, useValue: systemClock },
    { provide: PROXY_SECRET, useFactory: () => proxySecret(process.env) },
  ],
  exports: [BOOKING_STORE, CLOCK, PublicPages],
})
export class BookingModule {}
