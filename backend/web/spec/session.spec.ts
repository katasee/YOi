import {
  IDLE,
  needsFreshOffer,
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

function sent(unsureWindowIds: string[] = []) {
  return {
    load: ready(),
    picks: {
      ...NO_PICKS,
      serviceId: 's1',
      month: '2026-12',
      date: '2026-12-22',
      windowId: 'w1',
    },
    sending: { isSending: true, problem: null, unsureWindowIds },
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

  it('says it failed when the time is still free', () => {
    const state = settled(sent(), { kind: 'failed' }, ready());

    expect(state.sending.problem).toBe('failed');
    expect(state.picks.windowId).toBe('w1');
  });

  it('warns when the time is gone after a lost answer', () => {
    const state = settled(sent(), { kind: 'failed' }, ready([later]));

    expect(state.sending.problem).toBe('maybeBooked');
    expect(state.picks.windowId).toBeNull();
  });

  it('does not claim a failure when nothing answers', () => {
    const state = settled(sent(), { kind: 'failed' }, { phase: 'failed' });

    expect(state.sending.problem).toBe('noAnswer');
    expect(state.picks.windowId).toBe('w1');
  });

  it.each([
    [{ kind: 'failed' }],
    [{ kind: 'tooMany' }],
    [{ kind: 'maybeBooked' }],
    [{ kind: 'invalid', field: 'contact' }],
  ] as const)('remembers the lost answer through %p', (between) => {
    const lost = settled(sent(), { kind: 'failed' }, { phase: 'failed' });
    const next = settled(lost, between, { phase: 'failed' });
    const again = { ...next, picks: sent().picks };
    const state = settled(again, { kind: 'taken' }, ready([later]));

    expect(state.sending.problem).toBe('maybeBooked');
  });

  it('remembers every lost answer', () => {
    const state = settled(sent(['w1', 'w2']), { kind: 'taken' }, ready([]));

    expect(state.sending.problem).toBe('maybeBooked');
  });

  it('keeps the warning when the page closes', () => {
    const state = settled(sent(['w1']), { kind: 'closed' }, null);

    expect(state.sending.problem).toBe('maybeBooked');
  });

  it('shows a page that closed or disappeared meanwhile', () => {
    const gone = { phase: 'notFound' } as const;

    expect(settled(sent(), { kind: 'taken' }, gone).load).toEqual(gone);
  });

  it('calls another taken time taken after a lost answer', () => {
    const state = settled(sent(['w2']), { kind: 'taken' }, ready([later]));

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

describe('needsFreshOffer', () => {
  it.each([
    ['taken', true],
    ['serviceGone', true],
    ['maybeBooked', true],
    ['failed', true],
    ['tooMany', false],
    ['closed', false],
  ] as const)('answers for %p', (kind, expected) => {
    expect(needsFreshOffer({ kind })).toBe(expected);
  });
});
