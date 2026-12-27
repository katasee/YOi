import { Module } from '@nestjs/common';
import { ThrottlerModule } from '@nestjs/throttler';
import { PushModule } from '../push/push.module';
import { BOOKING_STORE } from './booking-store';
import { FirestoreBookingStore } from './firestore-booking-store';
import { BookingPageController } from './page/booking-page.controller';
import { CLOCK, systemClock } from './public/clock';
import { PublicBookingController } from './public/public-booking.controller';
import { proxySecret, throttlerOptions } from './public/throttling';

@Module({
  imports: [
    PushModule,
    ThrottlerModule.forRootAsync({
      useFactory: () => throttlerOptions(proxySecret(process.env)),
    }),
  ],
  controllers: [BookingPageController, PublicBookingController],
  providers: [
    { provide: BOOKING_STORE, useClass: FirestoreBookingStore },
    { provide: CLOCK, useValue: systemClock },
  ],
  exports: [BOOKING_STORE, CLOCK],
})
export class BookingModule {}
