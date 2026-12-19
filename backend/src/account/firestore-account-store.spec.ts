import type { App } from 'firebase-admin/app';
import { FirestoreAccountStore } from './firestore-account-store';

describe('FirestoreAccountStore', () => {
  const store = new FirestoreAccountStore({} as App);

  it.each(['', 'a/b/c', 'a/'])(
    'refuses the uid "%s" before reaching Firestore',
    async (uid) => {
      await expect(store.deleteUserData(uid)).rejects.toThrow('Invalid uid');
    },
  );
});
