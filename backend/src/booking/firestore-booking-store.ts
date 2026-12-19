import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { Firestore, getFirestore } from 'firebase-admin/firestore';
import { FIREBASE_APP } from '../firebase/firebase-app';
import { BookingPage } from './page/booking-page';
import { BookingStore, SlugTakenError } from './booking-store';

@Injectable()
export class FirestoreBookingStore implements BookingStore {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  private get firestore(): Firestore {
    return getFirestore(this.app);
  }

  async savePage(uid: string, page: BookingPage): Promise<void> {
    const settingsPath = `${userPath(uid)}/settings/bookingPage`;
    const settings = this.firestore.doc(settingsPath);
    const claimed = this.firestore.doc(`bookingPages/${page.slug}`);

    await this.firestore.runTransaction(async (transaction) => {
      const [current, owner] = await transaction.getAll(settings, claimed);

      if (owner.exists && owner.get('uid') !== uid) {
        throw new SlugTakenError();
      }
      const oldSlug: unknown = current.get('slug');
      if (typeof oldSlug === 'string' && oldSlug !== page.slug) {
        transaction.delete(this.firestore.doc(`bookingPages/${oldSlug}`));
      }
      transaction.set(claimed, { uid });
      transaction.set(settings, page);
    });
  }

  async hasOfferedService(uid: string): Promise<boolean> {
    const path = `${userPath(uid)}/services`;
    const services = await this.firestore
      .collection(path)
      .select('isActive')
      .get();

    return services.docs.some((service) => service.get('isActive') !== false);
  }
}

function userPath(uid: string): string {
  if (uid === '' || uid.includes('/')) {
    throw new Error('Invalid uid');
  }
  return `users/${uid}`;
}
