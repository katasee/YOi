import { checkSlug, SlugClaim } from './check-slug';

describe('checkSlug', () => {
  function claim(changes: Partial<SlugClaim> = {}): SlugClaim {
    return {
      uid: 'u1',
      slug: 'anya',
      savedSlug: null,
      holder: null,
      ...changes,
    };
  }

  it('gives a free address to a master without one', () => {
    expect(checkSlug(claim())).toBeNull();
  });

  it('lets her save her own address again', () => {
    const own = claim({ savedSlug: 'anya', holder: 'u1' });

    expect(checkSlug(own)).toBeNull();
  });

  it('gives her address back when its index entry is missing', () => {
    expect(checkSlug(claim({ savedSlug: 'anya' }))).toBeNull();
  });

  it("refuses another master's address", () => {
    expect(checkSlug(claim({ holder: 'u2' }))).toBe('slug-taken');
  });

  it.each([null, 'u2'])(
    'refuses a different address once one is saved, holder %s',
    (holder) => {
      const other = claim({ savedSlug: 'anya.nails', holder });

      expect(checkSlug(other)).toBe('slug-locked');
    },
  );
});
