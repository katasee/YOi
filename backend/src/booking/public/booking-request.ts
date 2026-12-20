import {
  canonicalPhone,
  Messenger,
  Network,
  normalizeHandle,
} from '../contact';
import { Input, record, refuse, requiredText } from '../input';

export type ClientContact =
  | { network: Network; handle: string }
  | { phone: string; messengers: Messenger[] };

export interface BookingRequest {
  slotId: string;
  serviceId: string;
  name: string;
  contact: ClientContact;
}

const NETWORKS: readonly string[] = ['instagram', 'telegram'];

const MESSENGERS: readonly string[] = ['whatsapp', 'viber', 'telegram'];

export function parseBookingRequest(body: unknown): BookingRequest {
  const input = record(body, 'body');

  if (input.consent !== true) {
    refuse('consent');
  }
  if (input.website !== undefined && input.website !== '') {
    refuse('website');
  }
  return {
    slotId: id(input, 'slotId'),
    serviceId: id(input, 'serviceId'),
    name: requiredText(input, 'name', 200),
    contact: contact(record(input.contact, 'contact')),
  };
}

const RESERVED_ID = /^(\.{1,2}|__.*__)$/;

function id(input: Input, field: string): string {
  const value = requiredText(input, field, 128);

  return value.includes('/') || RESERVED_ID.test(value) ? refuse(field) : value;
}

function contact(input: Input): ClientContact {
  if (input.network === undefined) {
    return phoneContact(input);
  }
  const network = contactText(input, 'network');

  if (!NETWORKS.includes(network)) {
    refuse('contact');
  }
  const typed = contactText(input, 'handle');
  const handle = normalizeHandle(typed, network as Network);
  return handle.length > 0
    ? { network: network as Network, handle }
    : refuse('contact');
}

function phoneContact(input: Input): ClientContact {
  const phone =
    canonicalPhone(contactText(input, 'phone')) ?? refuse('contact');

  return { phone, messengers: messengers(input.messengers) };
}

function contactText(input: Input, field: string): string {
  const value = input[field];

  return typeof value === 'string' ? value : refuse('contact');
}

function messengers(value: unknown): Messenger[] {
  if (!Array.isArray(value) || value.length === 0) {
    refuse('contact');
  }
  if (!value.every((item) => MESSENGERS.includes(item as string))) {
    refuse('contact');
  }
  return [...new Set(value as Messenger[])];
}
