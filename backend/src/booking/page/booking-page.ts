import { BadRequestException } from '@nestjs/common';
import { internationalPhone, normalizeHandle, SocialNetwork } from '../contact';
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

type Input = Record<string, unknown>;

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

function requiredText(input: Input, field: string, maxLength: number): string {
  const value = text(input, field).trim();

  return value.length > 0 && value.length <= maxLength ? value : refuse(field);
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

function flag(input: Input, field: string): boolean {
  const value = input[field];

  return typeof value === 'boolean' ? value : refuse(field);
}

function text(input: Input, field: string): string {
  const value = input[field];

  return typeof value === 'string' ? value : refuse(field);
}

function record(value: unknown, field: string): Input {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as Input)
    : refuse(field);
}

function refuse(field: string): never {
  throw new BadRequestException({ code: 'invalid', field });
}
