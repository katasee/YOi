import { Module } from '@nestjs/common';
import { BOOKING_STORE } from './booking-store';
import { FirestoreBookingStore } from './firestore-booking-store';
import { BookingPageController } from './page/booking-page.controller';
import { CLOCK, systemClock } from './public/clock';
import { PublicBookingController } from './public/public-booking.controller';

@Module({
  controllers: [BookingPageController, PublicBookingController],
  providers: [
    { provide: BOOKING_STORE, useClass: FirestoreBookingStore },
    { provide: CLOCK, useValue: systemClock },
  ],
})
export class BookingModule {}
