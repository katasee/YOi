import type { App } from 'firebase-admin/app';
import { FirestoreBookingStore } from './firestore-booking-store';
import { NewBooking } from './booking-store';

const booking: NewBooking = {
  request: {
    slotId: '2026-12-22_1000',
    serviceId: 's1',
    name: 'Оля',
    contact: { network: 'instagram', handle: 'olya' },
  },
  now: new Date('2026-12-21T08:00:00Z'),
};

describe('FirestoreBookingStore', () => {
  const store = new FirestoreBookingStore({} as App);

  it.each(['', 'a/b/c', 'a/'])(
    'refuses the uid "%s" before reaching Firestore',
    async (uid) => {
      await expect(store.hasOfferedService(uid)).rejects.toThrow('Invalid uid');
      await expect(store.loadSlugState(uid, 'anya')).rejects.toThrow(
        'Invalid uid',
      );
      await expect(store.releasePage(uid, booking.now)).rejects.toThrow(
        'Invalid uid',
      );
      await expect(store.book(uid, booking, () => null)).rejects.toThrow(
        'Invalid uid',
      );
    },
  );
});
