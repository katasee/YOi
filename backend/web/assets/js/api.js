import { bookingOutcome } from './outcome.js';

/**
 * @typedef {import('./session.js').Load} Load
 * @typedef {import('./outcome.js').Outcome} Outcome
 */

/**
 * @param {string} slug
 * @returns {Promise<Load>}
 */
export async function loadOffer(slug) {
  try {
    const response = await fetch(`${pageUrl(slug)}/data`);
    if (response.status === 404) {
      return { phase: 'notFound' };
    }
    return response.ok
      ? { phase: 'ready', offer: await response.json() }
      : { phase: 'failed' };
  } catch {
    return { phase: 'failed' };
  }
}

/**
 * @param {string} slug
 * @param {ReturnType<typeof import('./form.js').bookingBody>} body
 * @returns {Promise<Outcome>}
 */
export async function sendBooking(slug, body) {
  try {
    const response = await fetch(`${pageUrl(slug)}/bookings`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    const answer = await response.json().catch(() => null);
    return bookingOutcome(response.status, answer);
  } catch {
    return { kind: 'failed' };
  }
}

/**
 * @param {string} slug
 * @returns {string}
 */
function pageUrl(slug) {
  return `/book/${encodeURIComponent(slug)}`;
}
