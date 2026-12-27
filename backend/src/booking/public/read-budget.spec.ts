import { Logger, ServiceUnavailableException } from '@nestjs/common';
import { DAILY_READS, ReadBudget } from './read-budget';

describe('ReadBudget', () => {
  let now: Date;
  let budget: ReadBudget;
  let warn: jest.SpyInstance;

  beforeEach(() => {
    now = new Date('2026-12-21T12:00:00Z');
    budget = new ReadBudget({ now: () => now });
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();
  });

  afterEach(() => {
    warn.mockRestore();
  });

  it('allows reads until the day is spent', () => {
    budget.spend(DAILY_READS - 1);
    expect(() => budget.check()).not.toThrow();

    budget.spend(1);
    expect(() => budget.check()).toThrow(ServiceUnavailableException);
  });

  it('starts again at midnight Pacific, like the Firestore quota', () => {
    budget.spend(DAILY_READS);

    now = new Date('2026-12-22T07:59:59Z');
    expect(() => budget.check()).toThrow(ServiceUnavailableException);

    now = new Date('2026-12-22T08:00:00Z');
    expect(() => budget.check()).not.toThrow();
  });

  it('warns once a day', () => {
    budget.spend(DAILY_READS);
    budget.spend(10);
    expect(warn).toHaveBeenCalledTimes(1);

    now = new Date('2026-12-22T08:00:00Z');
    budget.spend(DAILY_READS + 5);
    expect(warn).toHaveBeenCalledTimes(2);
  });
});
