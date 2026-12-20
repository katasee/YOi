import { canonicalPhone, internationalPhone, normalizeHandle } from './contact';

describe('normalizeHandle', () => {
  it.each([
    ['https://instagram.com/Olena.K/', 'instagram', 'olena.k'],
    ['@Olena_K', 'telegram', 'olena_k'],
    ['t.me/olena_k', 'telegram', 'olena_k'],
    ['a.b', 'telegram', 'ab'],
  ] as const)('reads %p on %p as %p', (text, network, handle) => {
    expect(normalizeHandle(text, network)).toBe(handle);
  });
});

describe('canonicalPhone', () => {
  it.each([
    ['600 123 456', null],
    ['+48 600 123 456', '+48600123456'],
    ['+380 50 123 45 67', '+380501234567'],
    ['380501234567', '+380501234567'],
    ['+49 1512 3456789', null],
  ])('reads %p as %p', (text, phone) => {
    expect(canonicalPhone(text)).toBe(phone);
  });
});

describe('internationalPhone', () => {
  it.each([
    ['+49 1512 3456789', '+4915123456789'],
    ['+1 (212) 555-0100', '+12125550100'],
    ['+48 600 123 456', '+48600123456'],
    ['+7 701 234 5678', '+77012345678'],
    ['600 123 456', null],
    ['+123', null],
    ['+0 600 123 456', null],
    ['+7 912 345 67 89', null],
    ['+7 495 123 45 67', null],
    ['+375 29 123 45 67', null],
  ])('reads %p as %p', (text, phone) => {
    expect(internationalPhone(text)).toBe(phone);
  });
});
