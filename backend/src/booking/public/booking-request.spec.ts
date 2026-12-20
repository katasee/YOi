import { BadRequestException } from '@nestjs/common';
import { parseBookingRequest } from './booking-request';

function body(changes: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    slotId: '2026-12-22_1000',
    serviceId: 's1',
    name: '  Оля ',
    contact: { network: 'instagram', handle: '@Anya.Nails' },
    consent: true,
    website: '',
    ...changes,
  };
}

function refusedField(input: unknown): unknown {
  try {
    parseBookingRequest(input);
  } catch (error) {
    if (error instanceof BadRequestException) {
      return (error.getResponse() as { field: string }).field;
    }
    throw error;
  }
  return undefined;
}

describe('parseBookingRequest', () => {
  it('reads an Instagram booking', () => {
    expect(parseBookingRequest(body())).toEqual({
      slotId: '2026-12-22_1000',
      serviceId: 's1',
      name: 'Оля',
      contact: { network: 'instagram', handle: 'anya.nails' },
    });
  });

  it('reads a phone booking', () => {
    const contact = {
      phone: '050 123 45 67',
      messengers: ['viber', 'viber', 'telegram'],
    };

    expect(parseBookingRequest(body({ contact })).contact).toEqual({
      phone: '+380501234567',
      messengers: ['viber', 'telegram'],
    });
  });

  it('reads a booking without the honeypot field', () => {
    expect(refusedField(body({ website: undefined }))).toBeUndefined();
  });

  it.each([
    ['an empty name', body({ name: ' ' }), 'name'],
    ['a long name', body({ name: 'а'.repeat(201) }), 'name'],
    ['a slot path', body({ slotId: 'a/b' }), 'slotId'],
    ['a long slot id', body({ slotId: 'a'.repeat(129) }), 'slotId'],
    ['a parent path slot id', body({ slotId: '..' }), 'slotId'],
    ['a reserved service id', body({ serviceId: '__all__' }), 'serviceId'],
    ['no service', body({ serviceId: undefined }), 'serviceId'],
    [
      'an empty handle',
      body({ contact: { network: 'instagram', handle: '@@@' } }),
      'contact',
    ],
    [
      'a network with no handle',
      body({ contact: { network: 'telegram' } }),
      'contact',
    ],
    [
      'a network the card has no field for',
      body({ contact: { network: 'facebook', handle: 'olya' } }),
      'contact',
    ],
    [
      'a phone outside Poland and Ukraine',
      body({ contact: { phone: '+7 999 123 45 67', messengers: ['viber'] } }),
      'contact',
    ],
    ['no phone', body({ contact: { messengers: ['viber'] } }), 'contact'],
    [
      'a phone with no messenger',
      body({ contact: { phone: '600 123 456', messengers: [] } }),
      'contact',
    ],
    [
      'an unknown messenger',
      body({ contact: { phone: '600 123 456', messengers: ['sms'] } }),
      'contact',
    ],
    ['no consent', body({ consent: false }), 'consent'],
    ['a filled honeypot', body({ website: 'x' }), 'website'],
    ['no body', null, 'body'],
  ])('refuses %s', (_name, input, field) => {
    expect(refusedField(input)).toBe(field);
  });
});
