const SLUG_HOLD_DAYS = 14;
const DAY_MS = 24 * 60 * 60 * 1000;

export type SlugHolder = { uid: string } | { heldUntil: Date };

export interface SlugState {
  savedSlug: string | null;
  holder: SlugHolder | null;
}

export interface SlugClaim extends SlugState {
  uid: string;
  slug: string;
  now: Date;
}

export type SlugRefusal = 'slug-locked' | 'slug-taken';

export type SlugCheck = (claim: SlugClaim) => SlugRefusal | null;

export function checkSlug(claim: SlugClaim): SlugRefusal | null {
  const { uid, slug, savedSlug, holder, now } = claim;

  if (savedSlug !== null && savedSlug !== slug) {
    return 'slug-locked';
  }
  if (holder === null) {
    return null;
  }
  if ('uid' in holder) {
    return holder.uid === uid ? null : 'slug-taken';
  }
  const isUnfinishedDeletion = savedSlug === slug;

  return isUnfinishedDeletion || holder.heldUntil <= now ? null : 'slug-taken';
}

export function slugHeldUntil(releasedAt: Date): Date {
  return new Date(releasedAt.getTime() + SLUG_HOLD_DAYS * DAY_MS);
}

export class SlugRefusedError extends Error {
  constructor(readonly refusal: SlugRefusal) {
    super(refusal);
  }
}
