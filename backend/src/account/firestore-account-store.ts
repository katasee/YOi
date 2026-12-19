import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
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
    await firestore.recursiveDelete(firestore.doc(`users/${uid}`));
  }
}
