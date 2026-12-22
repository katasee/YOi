import {
  bookingBody,
  emptyForm,
  formatPhoneInput,
  missingDetail,
} from '../assets/js/form.js';

function form(changes: Partial<ReturnType<typeof emptyForm>> = {}) {
  return { ...emptyForm('en'), ...changes };
}

const filled = form({ name: 'Оля', handle: 'olya', consent: true });

describe('emptyForm', () => {
  it.each([
    ['uk', '+380'],
    ['pl', '+48'],
    ['en', '+48'],
  ] as const)('starts a %s page with %s', (lang, country) => {
    expect(emptyForm(lang)).toEqual({
      name: '',
      network: 'instagram',
      handle: '',
      country,
      phone: '',
      messengers: [],
      consent: false,
      website: '',
    });
  });
});

describe('formatPhoneInput', () => {
  it.each([
    ['600123456', '+48', '600 123 456'],
    ['+48 600-123-456', '+48', '600 123 456'],
    ['6001234567', '+48', '600 123 456'],
    ['60', '+48', '60'],
    ['0501234567', '+380', '50 123 45 67'],
    ['+380501234567', '+380', '50 123 45 67'],
    ['501', '+380', '50 1'],
  ] as const)('reads %p for %s as %p', (text, country, expected) => {
    expect(formatPhoneInput(text, country)).toBe(expected);
  });
});

describe('missingDetail', () => {
  it.each([
    ['an empty form', form(), 'name'],
    ['a blank name', form({ name: ' ' }), 'name'],
    [
      'a handle with nothing allowed',
      form({ name: 'Оля', handle: '@' }),
      'contact',
    ],
    ['no consent', form({ name: 'Оля', handle: 'olya' }), 'consent'],
    [
      'a short phone',
      form({ name: 'Оля', network: 'phone', phone: '600 123 45' }),
      'contact',
    ],
    [
      'a phone with no messenger',
      form({ name: 'Оля', network: 'phone', phone: '600 123 456' }),
      'messenger',
    ],
    ['nothing', filled, null],
  ])('asks for the next detail after %s', (_name, input, expected) => {
    expect(missingDetail(input)).toBe(expected);
  });
});

describe('bookingBody', () => {
  it('sends an Instagram contact as typed', () => {
    const input = form({
      name: ' Оля ',
      handle: '@Olya',
      consent: true,
      website: 'bot',
    });

    expect(bookingBody(input, 'slot', 'service')).toEqual({
      slotId: 'slot',
      serviceId: 'service',
      name: 'Оля',
      contact: { network: 'instagram', handle: '@Olya' },
      consent: true,
      website: 'bot',
    });
  });

  it('sends a phone with its country code', () => {
    const input = form({
      ...filled,
      network: 'phone',
      country: '+380',
      phone: '50 123 45 67',
      messengers: ['viber'],
    });

    expect(bookingBody(input, 'slot', 'service').contact).toEqual({
      phone: '+380501234567',
      messengers: ['viber'],
    });
  });
});
