export interface SlugClaim {
  uid: string;
  slug: string;
  savedSlug: string | null;
  holder: string | null;
}

export type SlugRefusal = 'slug-locked' | 'slug-taken';

export type SlugCheck = (claim: SlugClaim) => SlugRefusal | null;

export function checkSlug(claim: SlugClaim): SlugRefusal | null {
  const { uid, slug, savedSlug, holder } = claim;

  if (savedSlug !== null && savedSlug !== slug) {
    return 'slug-locked';
  }
  return holder === null || holder === uid ? null : 'slug-taken';
}

export class SlugRefusedError extends Error {
  constructor(readonly refusal: SlugRefusal) {
    super(refusal);
  }
}
