import {
  bookingBody,
  caretPosition,
  emptyForm,
  isHandle,
  missingDetail,
  readPhoneInput,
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

describe('readPhoneInput', () => {
  it.each([
    ['600123456', '+48', '+48', '600 123 456'],
    ['+48 600-123-456', '+48', '+48', '600 123 456'],
    ['6001234567', '+48', '+48', '6001234567'],
    ['486 001 2345', '+48', '+48', '4860012345'],
    ['48600123456', '+48', '+48', '600 123 456'],
    ['80501234567', '+380', '+380', '80501234567'],
    ['491701234567', '+48', '+48', '491701234567'],
    ['+48 600 123 4567', '+48', '+48', '6001234567'],
    ['60', '+48', '+48', '60'],
    ['0501234567', '+380', '+380', '50 123 45 67'],
    ['380501234567', '+380', '+380', '50 123 45 67'],
    ['+380 050 123 45 67', '+380', '+380', '50 123 45 67'],
    ['501', '+380', '+380', '50 1'],
    ['+380 50 123 45 67', '+48', '+380', '50 123 45 67'],
    ['380501234567', '+48', '+380', '50 123 45 67'],
    ['0048 600 123 456', '+380', '+48', '600 123 456'],
    ['+3', '+48', '+48', '+3'],
    ['+49 151 234 56789', '+48', '+48', '+4915123456789'],
  ] as const)('reads %p under %s as %s %p', (text, picked, country, phone) => {
    expect(readPhoneInput(text, picked)).toEqual({ country, phone });
  });
});

describe('caretPosition', () => {
  it.each([
    ['600 123 456', 0, 11],
    ['600 123 456', 3, 7],
    ['600 123 456', 5, 5],
    ['600 123 456', 9, 0],
    ['60', 4, 0],
  ])('in %p with %p digits after the caret is %p', (text, after, expected) => {
    expect(caretPosition(text, after)).toBe(expected);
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
    [
      'a username with forbidden characters',
      form({ name: 'Оля', network: 'telegram', handle: 'olya.nails' }),
      'handle',
    ],
    ['no phone', form({ name: 'Оля', network: 'phone' }), 'contact'],
    ['no consent', form({ name: 'Оля', handle: 'olya' }), 'consent'],
    [
      'a short phone',
      form({ name: 'Оля', network: 'phone', phone: '600 123 45' }),
      'phone',
    ],
    [
      'a Ukrainian number under the Polish code',
      form({ name: 'Оля', network: 'phone', phone: '050 123 456' }),
      'phone',
    ],
    [
      'a number with an extra digit',
      form({ name: 'Оля', network: 'phone', phone: '4860012345' }),
      'phone',
    ],
    [
      'a number from another country',
      form({ name: 'Оля', network: 'phone', phone: '+4915123456789' }),
      'phone',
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

describe('isHandle', () => {
  it.each([
    ['olya.nails', 'instagram', true],
    ['@Olya_K', 'instagram', true],
    [' olya ', 'telegram', true],
    ['https://www.instagram.com/olya.nails/?hl=pl', 'instagram', true],
    ['t.me/olya', 'telegram', true],
    ['olya.nails', 'telegram', false],
    ['Оля K', 'instagram', false],
    ['olya k', 'instagram', false],
    ['olya@gmail.com', 'instagram', false],
    ['https://t.me/olya', 'instagram', false],
    ['+48 600 123 456', 'telegram', false],
    ['instagram.com/', 'instagram', false],
    ['a'.repeat(31), 'instagram', false],
    ['a'.repeat(32), 'telegram', true],
  ] as const)('checks %p on %s', (text, network, expected) => {
    expect(isHandle(text, network)).toBe(expected);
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
