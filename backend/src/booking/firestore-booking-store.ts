import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { Firestore, getFirestore } from 'firebase-admin/firestore';
import { FIREBASE_APP } from '../firebase/firebase-app';
import {
  BookingStore,
  FoundPage,
  SlugTakenError,
  StoredOffer,
} from './booking-store';
import { BookingPage } from './page/booking-page';
import { StoredService } from './public/offered-services';
import { StoredSlot } from './public/offered-windows';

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

  async findPage(slug: string): Promise<FoundPage | null> {
    const index = await this.firestore.doc(`bookingPages/${slug}`).get();
    const uid: unknown = index.get('uid');
    if (typeof uid !== 'string') {
      return null;
    }
    const settingsPath = `${userPath(uid)}/settings/bookingPage`;
    const settings = await this.firestore.doc(settingsPath).get();

    return settings.exists
      ? { uid, page: settings.data() as BookingPage }
      : null;
  }

  async loadOffer(uid: string, fromDate: string): Promise<StoredOffer> {
    const path = userPath(uid);
    const [user, services, slots] = await Promise.all([
      this.firestore.doc(path).get(),
      this.firestore.collection(`${path}/services`).get(),
      this.firestore
        .collection(`${path}/slots`)
        .where('date', '>=', fromDate)
        .get(),
    ]);
    const currency: unknown = user.get('currency');

    return {
      currency: typeof currency === 'string' ? currency : 'PLN',
      services: services.docs.map(
        (service) => ({ ...service.data(), id: service.id }) as StoredService,
      ),
      slots: slots.docs.map(
        (slot) => ({ ...slot.data(), id: slot.id }) as StoredSlot,
      ),
    };
  }
}

function userPath(uid: string): string {
  if (uid === '' || uid.includes('/')) {
    throw new Error('Invalid uid');
  }
  return `users/${uid}`;
}
