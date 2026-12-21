/**
 * @typedef {{ date: string, time: string, serviceName: string, servicePrice: number, startsAt: string }} Booked
 * @typedef {'name' | 'contact' | 'consent'} InvalidField
 * @typedef {{ kind: 'booked', booked: Booked } | { kind: 'taken' | 'serviceGone' | 'closed' | 'notFound' | 'tooMany' | 'failed' } | { kind: 'invalid', field: InvalidField }} Outcome
 */

/** @type {Record<string, 'taken' | 'serviceGone' | 'closed'>} */
const CONFLICTS = {
  taken: 'taken',
  'service-gone': 'serviceGone',
  closed: 'closed',
};

/** @type {readonly string[]} */
const INVALID_FIELDS = ['name', 'contact', 'consent'];

/**
 * @param {number} status
 * @param {unknown} body
 * @returns {Outcome}
 */
export function bookingOutcome(status, body) {
  const { code, field } = /** @type {{ code?: unknown, field?: unknown }} */ (
    body ?? {}
  );

  switch (status) {
    case 201:
      return { kind: 'booked', booked: /** @type {Booked} */ (body) };
    case 409:
      return { kind: CONFLICTS[String(code)] ?? 'taken' };
    case 404:
      return { kind: 'notFound' };
    case 400:
      return typeof field === 'string' && INVALID_FIELDS.includes(field)
        ? { kind: 'invalid', field: /** @type {InvalidField} */ (field) }
        : { kind: 'failed' };
    case 429:
      return { kind: 'tooMany' };
    default:
      return { kind: 'failed' };
  }
}
