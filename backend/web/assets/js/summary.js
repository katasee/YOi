import { windowMonths } from './calendar.js';

/**
 * @template {{ id: string }} Service
 * @template {{ id: string }} Window
 * @param {{ services: Service[], windows: Window[] }} offer
 * @param {{ serviceId: string | null, windowId: string | null }} picks
 * @returns {{ service: Service | null, window: Window | null, missing: 'service' | 'time' | null }}
 */
export function bookingSummary(offer, picks) {
  const service = offer.services.find(({ id }) => id === picks.serviceId) ?? null;
  const window = offer.windows.find(({ id }) => id === picks.windowId) ?? null;

  if (service === null) {
    return { service, window: null, missing: 'service' };
  }
  return { service, window, missing: window === null ? 'time' : null };
}

/**
 * @param {import('./view.js').Picks} picks
 * @param {{ services: { id: string }[], windows: { id: string, date: string, time: string }[] }} offer
 * @returns {import('./view.js').Picks}
 */
export function refreshedPicks(picks, { services, windows }) {
  const months = windowMonths(windows);
  const { serviceId, month, date, windowId } = picks;

  return {
    ...picks,
    serviceId: services.some(({ id }) => id === serviceId) ? serviceId : null,
    month:
      month !== null && months.includes(month) ? month : (months[0] ?? null),
    date: windows.some((window) => window.date === date) ? date : null,
    windowId: windows.some(({ id }) => id === windowId) ? windowId : null,
  };
}
