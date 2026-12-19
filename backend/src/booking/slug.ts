const RESERVED = new Set([
  'api',
  'admin',
  'book',
  'yoi',
  'health',
  'me',
  'account',
  'privacy',
  'support',
]);

const SLUG = /^[a-z0-9](?:[a-z0-9._-]{1,28})[a-z0-9]$/;

export function normalizeSlug(raw: string): string | null {
  const slug = raw.trim().toLowerCase();

  return SLUG.test(slug) && !RESERVED.has(slug) ? slug : null;
}
