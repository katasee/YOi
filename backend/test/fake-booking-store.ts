import { BookingPage } from '../src/booking/page/booking-page';
import {
  BookingCheck,
  BookingStore,
  CompletedBooking,
  FoundPage,
  NewBooking,
  SlugTakenError,
  StoredOffer,
} from '../src/booking/booking-store';
import {
  BookingRequest,
  ClientContact,
} from '../src/booking/public/booking-request';
import {
  bookingEvent,
  BookingNotification,
  bookingNotification,
} from '../src/booking/public/booking-notification';
import { BookingRefusedError } from '../src/booking/public/check-booking';
import { StoredService } from '../src/booking/public/offered-services';
import { StoredSlot } from '../src/booking/public/offered-windows';

export interface StoredClient {
  id: string;
  name: string;
  instagram?: string;
  telegram?: string;
  phone?: string;
  messengers?: string[];
}

export interface BookedStoredSlot extends StoredSlot {
  serviceId?: string;
  serviceName?: string;
  servicePrice?: number;
  bookedOnline?: boolean;
}

export class FakeBookingStore implements BookingStore {
  readonly pages = new Map<string, BookingPage>();
  readonly slugOwners = new Map<string, string>();
  readonly offeredServices = new Set<string>();
  readonly currencies = new Map<string, string>();
  readonly services = new Map<string, StoredService[]>();
  readonly slots = new Map<string, BookedStoredSlot[]>();
  readonly clients = new Map<string, StoredClient[]>();
  readonly notifications = new Map<string, BookingNotification[]>();

  savePage(uid: string, page: BookingPage): Promise<void> {
    const owner = this.slugOwners.get(page.slug);
    if (owner !== undefined && owner !== uid) {
      return Promise.reject(new SlugTakenError());
    }
    const oldSlug = this.pages.get(uid)?.slug;
    if (oldSlug !== undefined) {
      this.slugOwners.delete(oldSlug);
    }
    this.slugOwners.set(page.slug, uid);
    this.pages.set(uid, page);
    return Promise.resolve();
  }

  hasOfferedService(uid: string): Promise<boolean> {
    return Promise.resolve(this.offeredServices.has(uid));
  }

  findPage(slug: string): Promise<FoundPage | null> {
    const uid = this.slugOwners.get(slug);
    const page = uid === undefined ? undefined : this.pages.get(uid);
    return Promise.resolve(
      uid === undefined || page === undefined ? null : { uid, page },
    );
  }

  loadOffer(uid: string, fromDate: string): Promise<StoredOffer> {
    return Promise.resolve({
      currency: this.currencies.get(uid) ?? 'PLN',
      services: this.services.get(uid) ?? [],
      slots: (this.slots.get(uid) ?? []).filter(
        (slot) => slot.date >= fromDate,
      ),
    });
  }

  releasePage(uid: string): Promise<void> {
    const slug = this.pages.get(uid)?.slug;
    if (slug !== undefined && this.slugOwners.get(slug) === uid) {
      this.slugOwners.delete(slug);
    }
    return Promise.resolve();
  }

  book(
    uid: string,
    booking: NewBooking,
    check: BookingCheck,
  ): Promise<CompletedBooking> {
    const { request, now } = booking;
    const slots = this.slots.get(uid) ?? [];
    const slot = slots.find((stored) => stored.id === request.slotId) ?? null;
    const service =
      (this.services.get(uid) ?? []).find(
        (stored) => stored.id === request.serviceId,
      ) ?? null;
    const refusal = check({ slot, service });

    if (refusal !== null || slot === null || service === null) {
      return Promise.reject(new BookingRefusedError(refusal ?? 'taken'));
    }
    const client = this.findOrAddClient(uid, request);
    delete slot.note;
    Object.assign(slot, {
      clientId: client.id,
      serviceId: service.id,
      serviceName: service.name,
      servicePrice: service.price,
      bookedOnline: true,
    });
    const booked = {
      date: slot.date,
      time: slot.time,
      serviceName: service.name,
      servicePrice: service.price,
    };
    const earlier = this.notifications.get(uid) ?? [];
    const notification = bookingNotification(booked, client, request.name, now);
    this.notifications.set(uid, [...earlier, notification]);
    return Promise.resolve({
      slot: booked,
      event: bookingEvent(`notification-${earlier.length + 1}`, notification),
    });
  }

  private findOrAddClient(uid: string, request: BookingRequest): StoredClient {
    const clients = this.clients.get(uid) ?? [];
    const found = clients.find((client) => matches(client, request.contact));

    if (found !== undefined) {
      if ('phone' in request.contact) {
        found.messengers = [
          ...new Set([
            ...(found.messengers ?? []),
            ...request.contact.messengers,
          ]),
        ];
      }
      return found;
    }
    const added: StoredClient =
      'network' in request.contact
        ? {
            id: `client-${clients.length + 1}`,
            name: request.name,
            [request.contact.network]: request.contact.handle,
          }
        : {
            id: `client-${clients.length + 1}`,
            name: request.name,
            phone: request.contact.phone,
            messengers: request.contact.messengers,
          };
    this.clients.set(uid, [...clients, added]);
    return added;
  }
}

function matches(client: StoredClient, contact: ClientContact): boolean {
  return 'network' in contact
    ? client[contact.network] === contact.handle
    : client.phone === contact.phone;
}
