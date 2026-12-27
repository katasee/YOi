import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import {
  CollectionReference,
  DocumentSnapshot,
  FieldValue,
  Firestore,
  getFirestore,
  Query,
  Timestamp,
  Transaction,
} from 'firebase-admin/firestore';
import { FIREBASE_APP } from '../firebase/firebase-app';
import {
  BookingCheck,
  BookingStore,
  CompletedBooking,
  FoundPage,
  NewBooking,
  PageSave,
  StoredOffer,
} from './booking-store';
import { BookingPage } from './page/booking-page';
import {
  SlugCheck,
  slugHeldUntil,
  SlugHolder,
  SlugRefusedError,
  SlugState,
} from './page/check-slug';
import {
  bookingEvent,
  bookingNotification,
} from './public/booking-notification';
import { BookingRequest, ClientContact } from './public/booking-request';
import { BookingRefusedError } from './public/check-booking';
import { StoredService } from './public/offered-services';
import { DateRange, StoredSlot } from './public/offered-windows';

const EXPIRED_HOLDS_PER_WRITE = 100;
const EXPIRED_PER_BOOKING = 100;

@Injectable()
export class FirestoreBookingStore implements BookingStore {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  private get firestore(): Firestore {
    return getFirestore(this.app);
  }

  async savePage(
    uid: string,
    { page, now }: PageSave,
    check: SlugCheck,
  ): Promise<void> {
    const path = settingsPath(uid);
    const settings = this.firestore.doc(path);
    const claimed = this.firestore.doc(`bookingPages/${page.slug}`);

    await this.firestore.runTransaction(async (transaction) => {
      const [[current, index], expired] = await Promise.all([
        transaction.getAll(settings, claimed),
        transaction.get(this.expiredHolds(now)),
      ]);
      const refusal = check({
        uid,
        slug: page.slug,
        ...slugState(current, index),
        now,
      });

      if (refusal !== null) {
        throw new SlugRefusedError(refusal);
      }
      expired.docs.forEach((hold) => transaction.delete(hold.ref));
      transaction.set(claimed, { uid });
      transaction.set(settings, page);
    });
  }

  async loadSlugState(uid: string, slug: string): Promise<SlugState> {
    const path = settingsPath(uid);
    const [current, index] = await this.firestore.getAll(
      this.firestore.doc(path),
      this.firestore.doc(`bookingPages/${slug}`),
    );

    return slugState(current, index);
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
    const path = settingsPath(uid);
    const settings = await this.firestore.doc(path).get();

    return settings.exists
      ? { uid, page: settings.data() as BookingPage }
      : null;
  }

  async loadOffer(uid: string, dates: DateRange): Promise<StoredOffer> {
    const path = userPath(uid);
    const [user, services, slots] = await Promise.all([
      this.firestore.doc(path).get(),
      this.firestore.collection(`${path}/services`).get(),
      this.firestore
        .collection(`${path}/slots`)
        .where('date', '>=', dates.from)
        .where('date', '<=', dates.to)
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

  async releasePage(uid: string, now: Date): Promise<string | null> {
    const path = settingsPath(uid);
    const settings = this.firestore.doc(path);

    return this.firestore.runTransaction(async (transaction) => {
      const [current, expired] = await Promise.all([
        transaction.get(settings),
        transaction.get(this.expiredHolds(now)),
      ]);
      const slug = textOrNull(current.get('slug'));
      const index =
        slug === null
          ? null
          : await transaction.get(this.firestore.doc(`bookingPages/${slug}`));

      expired.docs.forEach((hold) => transaction.delete(hold.ref));

      if (index?.get('uid') === uid) {
        transaction.set(index.ref, {
          heldUntil: Timestamp.fromDate(slugHeldUntil(now)),
        });
      }
      return slug;
    });
  }

  private expiredHolds(now: Date): Query {
    return this.firestore
      .collection('bookingPages')
      .where('heldUntil', '<=', Timestamp.fromDate(now))
      .limit(EXPIRED_HOLDS_PER_WRITE);
  }

  async book(
    uid: string,
    booking: NewBooking,
    check: BookingCheck,
  ): Promise<CompletedBooking> {
    const path = userPath(uid);
    const { request, now } = booking;
    const slotRef = this.firestore.doc(`${path}/slots/${request.slotId}`);
    const serviceRef = this.firestore.doc(
      `${path}/services/${request.serviceId}`,
    );
    const clients = this.firestore.collection(`${path}/clients`);
    const notifications = this.firestore.collection(
      `${path}/bookingNotifications`,
    );
    const [field, value] = clientKey(request.contact);

    return this.firestore.runTransaction(async (transaction) => {
      const [[slotDoc, serviceDoc], found, expired] = await Promise.all([
        transaction.getAll(slotRef, serviceRef),
        transaction.get(clients.where(field, '==', value).limit(1)),
        transaction.get(
          notifications
            .where('expiresAt', '<=', now)
            .limit(EXPIRED_PER_BOOKING),
        ),
      ]);
      const slot = stored<StoredSlot>(slotDoc);
      const service = stored<StoredService>(serviceDoc);
      const refusal = check({ slot, service });

      if (refusal !== null || slot === null || service === null) {
        throw new BookingRefusedError(refusal ?? 'taken');
      }
      const existing = found.docs.at(0);
      const clientId =
        existing?.id ?? addClient(transaction, clients, request, now);

      if (existing !== undefined && 'phone' in request.contact) {
        transaction.update(existing.ref, {
          messengers: FieldValue.arrayUnion(...request.contact.messengers),
        });
      }
      transaction.update(slotRef, {
        clientId,
        serviceId: service.id,
        serviceName: service.name,
        servicePrice: service.price,
        note: FieldValue.delete(),
        bookedOnline: true,
      });
      const booked = {
        date: slot.date,
        time: slot.time,
        serviceName: service.name,
        servicePrice: service.price,
      };
      const client = { id: clientId, name: existing?.get('name') as unknown };

      const notificationRef = notifications.doc();
      const notification = bookingNotification(
        booked,
        client,
        request.name,
        now,
      );

      transaction.create(notificationRef, notification);
      expired.docs.forEach((notification) =>
        transaction.delete(notification.ref),
      );
      return {
        slot: booked,
        event: bookingEvent(notificationRef.id, notification),
      };
    });
  }
}

function clientKey(contact: ClientContact): [string, string] {
  return 'network' in contact
    ? [contact.network, contact.handle]
    : ['phone', contact.phone];
}

function contactFields(contact: ClientContact): Record<string, unknown> {
  return 'network' in contact
    ? { [contact.network]: contact.handle }
    : { phone: contact.phone, messengers: contact.messengers };
}

function addClient(
  transaction: Transaction,
  clients: CollectionReference,
  request: BookingRequest,
  now: Date,
): string {
  const client = clients.doc();

  transaction.create(client, {
    name: request.name,
    ...contactFields(request.contact),
    createdAt: Timestamp.fromDate(now),
  });
  return client.id;
}

function slugState(
  current: DocumentSnapshot,
  index: DocumentSnapshot,
): SlugState {
  return {
    savedSlug: textOrNull(current.get('slug')),
    holder: slugHolder(index),
  };
}

function slugHolder(index: DocumentSnapshot): SlugHolder | null {
  const uid: unknown = index.get('uid');
  const heldUntil: unknown = index.get('heldUntil');

  if (typeof uid === 'string') {
    return { uid };
  }
  return heldUntil instanceof Timestamp
    ? { heldUntil: heldUntil.toDate() }
    : null;
}

function textOrNull(value: unknown): string | null {
  return typeof value === 'string' ? value : null;
}

function stored<T>(document: DocumentSnapshot): T | null {
  return document.exists
    ? ({ ...document.data(), id: document.id } as T)
    : null;
}

function userPath(uid: string): string {
  if (uid === '' || uid.includes('/')) {
    throw new Error('Invalid uid');
  }
  return `users/${uid}`;
}

function settingsPath(uid: string): string {
  return `${userPath(uid)}/settings/bookingPage`;
}
