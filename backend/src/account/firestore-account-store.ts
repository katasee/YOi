import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { Firestore, getFirestore } from 'firebase-admin/firestore';
import { FIREBASE_APP } from '../firebase/firebase-app';
import { AccountStore } from './account-store';

@Injectable()
export class FirestoreAccountStore implements AccountStore {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  async deleteUserData(uid: string): Promise<void> {
    if (uid === '' || uid.includes('/')) {
      throw new Error('Invalid uid');
    }
    const firestore = getFirestore(this.app);
    await freeBookingSlug(firestore, uid);
    await firestore.recursiveDelete(firestore.doc(`users/${uid}`));
  }
}

async function freeBookingSlug(firestore: Firestore, uid: string) {
  const settings = firestore.doc(`users/${uid}/settings/bookingPage`);

  await firestore.runTransaction(async (transaction) => {
    const slug: unknown = (await transaction.get(settings)).get('slug');

    if (typeof slug !== 'string') {
      return;
    }
    const index = firestore.doc(`bookingPages/${slug}`);
    const owner: unknown = (await transaction.get(index)).get('uid');

    if (owner === uid) {
      transaction.delete(index);
    }
  });
}
