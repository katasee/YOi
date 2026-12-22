import { bookingSummary, refreshedPicks } from '../assets/js/summary.js';

const offer = {
  services: [
    { id: 's1', name: 'Манікюр', price: 150 },
    { id: 's2', name: 'Педикюр', price: 180 },
  ],
  windows: [
    { id: 'w1', date: '2026-12-22', time: '12:00' },
    { id: 'w2', date: '2026-12-23', time: '10:00' },
  ],
};

function picks(serviceId: string | null, windowId: string | null) {
  return { serviceId, windowId };
}

describe('bookingSummary', () => {
  it('asks for everything before a service is picked', () => {
    expect(bookingSummary(offer, picks(null, null))).toEqual({
      service: null,
      window: null,
      missing: 'service',
    });
  });

  it('asks for a day and time after the service', () => {
    expect(bookingSummary(offer, picks('s2', null))).toEqual({
      service: offer.services[1],
      window: null,
      missing: 'time',
    });
  });

  it('has nothing missing once a time is picked', () => {
    expect(bookingSummary(offer, picks('s2', 'w1'))).toEqual({
      service: offer.services[1],
      window: offer.windows[0],
      missing: null,
    });
  });

  it('forgets a pick the offer no longer has', () => {
    expect(bookingSummary(offer, picks('gone', 'gone'))).toEqual({
      service: null,
      window: null,
      missing: 'service',
    });
  });
});

describe('refreshedPicks', () => {
  const picked = {
    serviceId: 's1',
    isPickingService: false,
    month: '2026-12',
    date: '2026-12-22',
    windowId: 'w1',
    isPickingTime: false,
  };

  it('keeps picks the offer still has', () => {
    expect(refreshedPicks(picked, offer)).toEqual(picked);
  });

  it('keeps the day when only the time is gone', () => {
    const windows = [{ id: 'w3', date: '2026-12-22', time: '15:00' }];

    expect(refreshedPicks(picked, { ...offer, windows })).toEqual({
      ...picked,
      windowId: null,
    });
  });

  it('moves to the first month left when the day and month are gone', () => {
    const windows = [{ id: 'w3', date: '2027-01-05', time: '15:00' }];

    expect(refreshedPicks(picked, { ...offer, windows })).toEqual({
      ...picked,
      month: '2027-01',
      date: null,
      windowId: null,
    });
  });

  it('has no month without windows', () => {
    expect(refreshedPicks(picked, { ...offer, windows: [] }).month).toBeNull();
  });

  it('forgets a service no longer offered', () => {
    const services = [offer.services[1]];

    expect(refreshedPicks(picked, { ...offer, services }).serviceId).toBeNull();
  });
});
