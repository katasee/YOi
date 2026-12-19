import { Module } from '@nestjs/common';
import { BookingPageController } from './page/booking-page.controller';
import { BOOKING_STORE } from './booking-store';
import { FirestoreBookingStore } from './firestore-booking-store';

@Module({
  controllers: [BookingPageController],
  providers: [{ provide: BOOKING_STORE, useClass: FirestoreBookingStore }],
})
export class BookingModule {}
