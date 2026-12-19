import { normalizeSlug } from './slug';

describe('normalizeSlug', () => {
  it.each([
    [' Anya.Nails ', 'anya.nails'],
    ['a_1-b.c', 'a_1-b.c'],
  ])('accepts %p as %p', (raw, slug) => {
    expect(normalizeSlug(raw)).toBe(slug);
  });

  it.each([
    'ab',
    'a'.repeat(31),
    '.anya',
    'anya-',
    'anya nails',
    'аня',
    'admin',
  ])('refuses %p', (raw) => {
    expect(normalizeSlug(raw)).toBeNull();
  });
});
