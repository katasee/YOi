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
export const IDLE = { isSending: false, problem: null, unsureWindowIds: [] };

/** @type {readonly (Problem | null)[]} */
const PICK_PROBLEMS = ['taken', 'serviceGone', 'maybeBooked'];

/**
 * @param {Outcome} outcome
 * @returns {boolean}
 */
export function needsFreshOffer({ kind }) {
  return ['taken', 'serviceGone', 'maybeBooked', 'failed'].includes(kind);
}

/**
 * @param {Session} session
 * @param {Outcome} outcome
 * @param {Load | null} fresh
 * @returns {Session}
 */
export function settled(session, outcome, fresh) {
  switch (outcome.kind) {
    case 'booked':
      return { ...session, sending: IDLE, booked: outcome.booked };
    case 'invalid':
      return withProblem(session, outcome.field);
    case 'tooMany':
      return withProblem(session, 'tooMany');
    case 'notFound':
      return { ...withProblem(session, null), load: { phase: 'notFound' } };
    case 'closed':
      return {
        ...withProblem(session, isUnsure(session) ? 'maybeBooked' : null),
        load: closed(session.load),
      };
    case 'serviceGone':
      return refreshed(
        withProblem(withPicks(session, { serviceId: null }), 'serviceGone'),
        fresh,
      );
    case 'taken':
      return refreshed(
        withProblem(
          withPicks(session, { windowId: null }),
          isUnsure(session) ? 'maybeBooked' : 'taken',
        ),
        fresh,
      );
    case 'maybeBooked':
      return refreshed(
        withProblem(
          withPicks(withUnsureWindow(session), { windowId: null }),
          'maybeBooked',
        ),
        fresh,
      );
    case 'failed':
      return afterLostAnswer(withUnsureWindow(session), fresh);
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
 * @param {Session} session
 * @param {Load | null} fresh
 * @returns {Session}
 */
function afterLostAnswer(session, fresh) {
  if (fresh === null || fresh.phase === 'failed') {
    return withProblem(session, 'noAnswer');
  }
  const next = refreshed(session, fresh);

  return withProblem(
    next,
    next.picks.windowId === null || !isOpen(fresh) ? 'maybeBooked' : 'failed',
  );
}

/**
 * @param {Session} session
 * @param {Problem | null} problem
 * @returns {Session}
 */
function withProblem(session, problem) {
  return {
    ...session,
    sending: { ...session.sending, isSending: false, problem },
  };
}

/**
 * @param {Session} session
 * @param {Partial<Picks>} changes
 * @returns {Session}
 */
function withPicks(session, changes) {
  return { ...session, picks: { ...session.picks, ...changes } };
}

/**
 * @param {Session} session
 * @returns {Session}
 */
function withUnsureWindow(session) {
  const { picks, sending } = session;
  const unsureWindowIds =
    picks.windowId === null
      ? sending.unsureWindowIds
      : [...sending.unsureWindowIds, picks.windowId];

  return { ...session, sending: { ...sending, unsureWindowIds } };
}

/**
 * @param {Session} session
 * @returns {boolean}
 */
function isUnsure({ picks, sending }) {
  return (
    picks.windowId !== null && sending.unsureWindowIds.includes(picks.windowId)
  );
}

/**
 * @param {Load} load
 * @returns {boolean}
 */
function isOpen(load) {
  return load.phase === 'ready' && load.offer.status === 'open';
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
