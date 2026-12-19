import type { App } from 'firebase-admin/app';
import { FirestoreBookingStore } from './firestore-booking-store';

describe('FirestoreBookingStore', () => {
  const store = new FirestoreBookingStore({} as App);

  it.each(['', 'a/b/c', 'a/'])(
    'refuses the uid "%s" before reaching Firestore',
    async (uid) => {
      await expect(store.hasOfferedService(uid)).rejects.toThrow('Invalid uid');
    },
  );
});
