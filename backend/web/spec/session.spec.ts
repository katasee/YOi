import {
  IDLE,
  NO_PICKS,
  settled,
  withoutFormProblem,
} from '../assets/js/session.js';

const master = { displayName: 'Аня' };
const booked = {
  date: '2026-12-22',
  time: '10:00',
  serviceName: 'Манікюр',
  servicePrice: 450,
  startsAt: '2026-12-22T09:00:00.000Z',
};
const window = { id: 'w1', date: '2026-12-22', time: '10:00' };
const later = { id: 'w2', date: '2026-12-22', time: '12:00' };

function ready(windows = [window, later]) {
  return {
    phase: 'ready' as const,
    offer: {
      status: 'open' as const,
      master,
      currency: 'PLN',
      services: [{ id: 's1', name: 'Манікюр', price: 450 }],
      windows,
      today: '2026-12-22',
    },
  };
}

function sent(unsureWindowId: string | null = null) {
  return {
    load: ready(),
    picks: {
      ...NO_PICKS,
      serviceId: 's1',
      month: '2026-12',
      date: '2026-12-22',
      windowId: 'w1',
    },
    sending: { isSending: true, problem: null, unsureWindowId },
    booked: null,
  };
}

describe('settled', () => {
  it('keeps the booking', () => {
    const state = settled(sent(), { kind: 'booked', booked }, null);

    expect(state.booked).toEqual(booked);
    expect(state.sending).toEqual(IDLE);
  });

  it('points at the refused field', () => {
    const outcome = { kind: 'invalid', field: 'contact' } as const;

    expect(settled(sent(), outcome, null).sending.problem).toBe('contact');
  });

  it('shows the missing page', () => {
    const state = settled(sent(), { kind: 'notFound' }, null);

    expect(state.load).toEqual({ phase: 'notFound' });
  });

  it('shows the closed page of the same master', () => {
    const state = settled(sent(), { kind: 'closed' }, null);

    expect(state.load).toEqual({
      phase: 'ready',
      offer: { status: 'closed', master },
    });
  });

  it('drops a taken time and keeps the day', () => {
    const state = settled(sent(), { kind: 'taken' }, ready([later]));

    expect(state.picks).toMatchObject({ date: '2026-12-22', windowId: null });
    expect(state.sending.problem).toBe('taken');
    expect(state.load).toEqual(ready([later]));
  });

  it('keeps the old offer when the reload fails', () => {
    const state = settled(sent(), { kind: 'taken' }, { phase: 'failed' });

    expect(state.load).toEqual(ready());
  });

  it('warns of a possible own booking after a lost answer', () => {
    const lost = settled(sent(), { kind: 'failed' }, null);
    const state = settled(lost, { kind: 'taken' }, ready([later]));

    expect(lost.sending.problem).toBe('failed');
    expect(state.sending.problem).toBe('maybeBooked');
  });

  it('calls another taken time taken after a lost answer', () => {
    const state = settled(sent('w2'), { kind: 'taken' }, ready([later]));

    expect(state.sending.problem).toBe('taken');
  });

  it('warns when the answer to a booking is unreadable', () => {
    const state = settled(sent(), { kind: 'maybeBooked' }, ready([later]));

    expect(state.picks.windowId).toBeNull();
    expect(state.sending.problem).toBe('maybeBooked');
  });

  it('drops a service that is gone and keeps the time', () => {
    const state = settled(sent(), { kind: 'serviceGone' }, ready());

    expect(state.picks).toMatchObject({ serviceId: null, windowId: 'w1' });
    expect(state.sending.problem).toBe('serviceGone');
  });
});

describe('withoutFormProblem', () => {
  it.each([
    ['contact', null],
    ['failed', null],
    ['taken', 'taken'],
    ['serviceGone', 'serviceGone'],
    ['maybeBooked', 'maybeBooked'],
  ] as const)('turns %p into %p', (problem, expected) => {
    expect(withoutFormProblem({ ...IDLE, problem }).problem).toBe(expected);
  });
});
