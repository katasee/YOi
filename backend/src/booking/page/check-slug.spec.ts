import { checkSlug, SlugClaim, slugHeldUntil } from './check-slug';

const now = new Date('2026-12-21T08:00:00Z');

describe('checkSlug', () => {
  function claim(changes: Partial<SlugClaim> = {}): SlugClaim {
    return {
      uid: 'u1',
      slug: 'anya',
      savedSlug: null,
      holder: null,
      now,
      ...changes,
    };
  }

  it('gives a free address to a master without one', () => {
    expect(checkSlug(claim())).toBeNull();
  });

  it('lets her save her own address again', () => {
    const own = claim({ savedSlug: 'anya', holder: { uid: 'u1' } });

    expect(checkSlug(own)).toBeNull();
  });

  it('gives her address back when its index entry is missing', () => {
    expect(checkSlug(claim({ savedSlug: 'anya' }))).toBeNull();
  });

  it("refuses another master's address", () => {
    expect(checkSlug(claim({ holder: { uid: 'u2' } }))).toBe('slug-taken');
  });

  it.each([null, { uid: 'u2' }])(
    'refuses a different address once one is saved, holder %j',
    (holder) => {
      const other = claim({ savedSlug: 'anya.nails', holder });

      expect(checkSlug(other)).toBe('slug-locked');
    },
  );

  it('refuses a held address until the last millisecond', () => {
    const heldUntil = new Date(now.getTime() + 1);

    expect(checkSlug(claim({ holder: { heldUntil } }))).toBe('slug-taken');
  });

  it('gives a held address back when her account deletion did not finish', () => {
    const heldUntil = new Date(now.getTime() + 1);
    const unfinished = claim({ savedSlug: 'anya', holder: { heldUntil } });

    expect(checkSlug(unfinished)).toBeNull();
  });

  it('frees a held address at its date', () => {
    expect(checkSlug(claim({ holder: { heldUntil: now } }))).toBeNull();
  });
});

describe('slugHeldUntil', () => {
  it('is 14 days later', () => {
    expect(slugHeldUntil(now)).toEqual(new Date('2027-01-04T08:00:00Z'));
  });
});
