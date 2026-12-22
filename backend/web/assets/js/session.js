import { refreshedPicks } from './summary.js';

/**
 * @typedef {import('./view.js').Offer} Offer
 * @typedef {import('./view.js').Picks} Picks
 * @typedef {import('./view.js').Problem} Problem
 * @typedef {import('./view.js').Sending} Sending
 * @typedef {import('./outcome.js').Booked} Booked
 * @typedef {import('./outcome.js').Outcome} Outcome
 * @typedef {{ phase: 'loading' | 'notFound' | 'failed' } | { phase: 'ready', offer: Offer }} Load
 * @typedef {{ load: Load, picks: Picks, sending: Sending, booked: Booked | null }} Session
 */

/** @type {Picks} */
export const NO_PICKS = {
  serviceId: null,
  isPickingService: false,
  month: null,
  date: null,
  windowId: null,
  isPickingTime: false,
};

/** @type {Sending} */
export const IDLE = { isSending: false, problem: null, unsureWindowId: null };

/** @type {readonly (Problem | null)[]} */
const PICK_PROBLEMS = ['taken', 'serviceGone', 'maybeBooked'];

/**
 * @param {Outcome} outcome
 * @returns {boolean}
 */
export function needsFreshOffer({ kind }) {
  return kind === 'taken' || kind === 'serviceGone' || kind === 'maybeBooked';
}

/**
 * @param {Session} session
 * @param {Outcome} outcome
 * @param {Load | null} fresh
 * @returns {Session}
 */
export function settled(session, outcome, fresh) {
  const { load, picks, sending } = session;
  const { unsureWindowId } = sending;

  switch (outcome.kind) {
    case 'booked':
      return { ...session, sending: IDLE, booked: outcome.booked };
    case 'invalid':
      return { ...session, sending: { ...IDLE, problem: outcome.field } };
    case 'notFound':
      return { ...session, sending: IDLE, load: { phase: 'notFound' } };
    case 'closed':
      return { ...session, sending: IDLE, load: closed(load) };
    case 'tooMany':
      return {
        ...session,
        sending: { isSending: false, problem: 'tooMany', unsureWindowId },
      };
    case 'failed':
      return {
        ...session,
        sending: {
          isSending: false,
          problem: 'failed',
          unsureWindowId: picks.windowId,
        },
      };
    case 'serviceGone':
      return refreshed(
        {
          ...session,
          picks: { ...picks, serviceId: null },
          sending: { ...IDLE, problem: 'serviceGone' },
        },
        fresh,
      );
    case 'taken':
    case 'maybeBooked': {
      const isUnsure =
        outcome.kind === 'maybeBooked' || picks.windowId === unsureWindowId;
      return refreshed(
        {
          ...session,
          picks: { ...picks, windowId: null },
          sending: { ...IDLE, problem: isUnsure ? 'maybeBooked' : 'taken' },
        },
        fresh,
      );
    }
  }
}

/**
 * @param {Sending} sending
 * @returns {Sending}
 */
export function withoutFormProblem(sending) {
  return PICK_PROBLEMS.includes(sending.problem)
    ? sending
    : { ...sending, problem: null };
}

/**
 * @param {Load} load
 * @returns {Load}
 */
function closed(load) {
  return load.phase === 'ready'
    ? {
        phase: 'ready',
        offer: { status: 'closed', master: load.offer.master },
      }
    : load;
}

/**
 * @param {Session} session
 * @param {Load | null} fresh
 * @returns {Session}
 */
function refreshed(session, fresh) {
  if (fresh === null || fresh.phase === 'failed') {
    return session;
  }
  if (fresh.phase !== 'ready' || fresh.offer.status === 'closed') {
    return { ...session, load: fresh };
  }
  return {
    ...session,
    load: fresh,
    picks: refreshedPicks(session.picks, fresh.offer),
  };
}
