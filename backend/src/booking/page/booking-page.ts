import { internationalPhone, normalizeHandle, SocialNetwork } from '../contact';
import { flag, Input, record, refuse, requiredText, text } from '../input';
import { normalizeSlug } from '../slug';

export interface Socials {
  instagram?: string;
  telegram?: string;
  facebook?: string;
  whatsapp?: string;
  viber?: string;
}

export interface BookingPage {
  isEnabled: boolean;
  slug: string;
  displayName: string;
  specialty?: string;
  about?: string;
  address?: string;
  socials?: Socials;
  timeZone: string;
}

export function parseBookingPage(body: unknown): BookingPage {
  const input = record(body, 'body');

  return {
    isEnabled: flag(input, 'isEnabled'),
    slug: slug(input),
    displayName: requiredText(input, 'displayName', 200),
    ...optionalText(input, 'specialty', 100),
    ...optionalText(input, 'about', 500),
    ...optionalText(input, 'address', 200),
    ...socials(input.socials),
    timeZone: timeZone(input),
  };
}

function socials(value: unknown): { socials?: Socials } {
  const input = value === undefined ? {} : record(value, 'socials');
  const socials: Socials = {
    ...handle(input, 'instagram'),
    ...handle(input, 'telegram'),
    ...handle(input, 'facebook'),
    ...phone(input, 'whatsapp'),
    ...phone(input, 'viber'),
  };

  return Object.keys(socials).length > 0 ? { socials } : {};
}

function slug(input: Input): string {
  return normalizeSlug(text(input, 'slug')) ?? refuse('slug');
}

function optionalText(input: Input, field: string, maxLength: number): Input {
  const value = (input[field] === undefined ? '' : text(input, field)).trim();

  if (value.length > maxLength) {
    refuse(field);
  }
  return value.length > 0 ? { [field]: value } : {};
}

function handle(input: Input, network: SocialNetwork): Input {
  const typed = optionalText(input, network, 200)[network];

  if (typeof typed !== 'string') {
    return {};
  }
  const value = normalizeHandle(typed, network);
  return value.length > 0 ? { [network]: value } : refuse(network);
}

function phone(input: Input, field: 'whatsapp' | 'viber'): Input {
  const typed = optionalText(input, field, 20)[field];

  if (typeof typed !== 'string') {
    return {};
  }
  return { [field]: internationalPhone(typed) ?? refuse(field) };
}

const FIXED_OFFSET_ZONE = /^([+-]|etc\/)/i;

function timeZone(input: Input): string {
  const value = text(input, 'timeZone');

  if (FIXED_OFFSET_ZONE.test(value)) {
    refuse('timeZone');
  }
  try {
    new Intl.DateTimeFormat('en', { timeZone: value });
  } catch {
    refuse('timeZone');
  }
  return value;
}
