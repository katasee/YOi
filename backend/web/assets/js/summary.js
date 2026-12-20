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
