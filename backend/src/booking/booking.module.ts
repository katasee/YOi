import { Module } from '@nestjs/common';
import { ThrottlerModule } from '@nestjs/throttler';
import { BOOKING_STORE } from './booking-store';
import { FirestoreBookingStore } from './firestore-booking-store';
import { BookingPageController } from './page/booking-page.controller';
import { CLOCK, systemClock } from './public/clock';
import { PublicBookingController } from './public/public-booking.controller';
import { throttlerOptions } from './public/throttling';

@Module({
  imports: [
    ThrottlerModule.forRootAsync({
      useFactory: () => throttlerOptions(process.env.PROXY_SECRET),
    }),
  ],
  controllers: [BookingPageController, PublicBookingController],
  providers: [
    { provide: BOOKING_STORE, useClass: FirestoreBookingStore },
    { provide: CLOCK, useValue: systemClock },
  ],
  exports: [BOOKING_STORE],
})
export class BookingModule {}
