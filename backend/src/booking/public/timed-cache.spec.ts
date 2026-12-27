import { TimedCache } from './timed-cache';

describe('TimedCache', () => {
  const start = new Date('2026-12-21T08:00:00Z');
  const after = (ms: number) => new Date(start.getTime() + ms);
  let cache: TimedCache<string>;

  beforeEach(() => {
    cache = new TimedCache<string>(60_000);
  });

  it('loads once until the lifetime is over', async () => {
    const load = jest
      .fn<Promise<string>, []>()
      .mockResolvedValueOnce('first')
      .mockResolvedValueOnce('second');

    expect(await cache.get('anya', start, load)).toBe('first');
    expect(await cache.get('anya', after(59_999), load)).toBe('first');
    expect(await cache.get('anya', after(60_000), load)).toBe('second');
  });

  it('shares one load between requests that come together', async () => {
    const load = jest.fn(() => Promise.resolve('offer'));

    await Promise.all([
      cache.get('anya', start, load),
      cache.get('anya', start, load),
    ]);

    expect(load).toHaveBeenCalledTimes(1);
  });

  it('keeps keys apart', async () => {
    await cache.get('anya', start, () => Promise.resolve('anya'));

    expect(
      await cache.get('olena', start, () => Promise.resolve('olena')),
    ).toBe('olena');
  });

  it('does not keep a failed load', async () => {
    const failed = cache.get('anya', start, () =>
      Promise.reject(new Error('unavailable')),
    );
    await expect(failed).rejects.toThrow('unavailable');

    expect(await cache.get('anya', start, () => Promise.resolve('ok'))).toBe(
      'ok',
    );
  });

  it('does not bring back a load that began before the delete', async () => {
    let finish: (value: string) => void = () => undefined;
    const old = cache.get(
      'anya',
      start,
      () => new Promise<string>((resolve) => (finish = resolve)),
    );
    cache.delete('anya');
    finish('old');
    await old;

    expect(await cache.get('anya', start, () => Promise.resolve('new'))).toBe(
      'new',
    );
  });

  it('keeps a newer load when an older one fails', async () => {
    let fail: (error: Error) => void = () => undefined;
    const old = cache.get(
      'anya',
      start,
      () => new Promise<string>((_resolve, reject) => (fail = reject)),
    );
    cache.delete('anya');
    await cache.get('anya', start, () => Promise.resolve('new'));
    fail(new Error('unavailable'));
    await expect(old).rejects.toThrow('unavailable');

    expect(await cache.get('anya', start, () => Promise.resolve('again'))).toBe(
      'new',
    );
  });

  it('changes what it keeps without extending its life', async () => {
    await cache.get('anya', start, () => Promise.resolve('old'));
    cache.update('anya', (value) => `${value} changed`);
    const load = () => Promise.resolve('new');

    expect(await cache.get('anya', after(59_999), load)).toBe('old changed');
    expect(await cache.get('anya', after(60_000), load)).toBe('new');
  });

  it('changes a load that is still on its way', async () => {
    let finish: (value: string) => void = () => undefined;
    void cache.get(
      'anya',
      start,
      () => new Promise<string>((resolve) => (finish = resolve)),
    );
    cache.update('anya', (value) => `${value} changed`);
    finish('old');

    expect(await cache.get('anya', start, () => Promise.resolve('new'))).toBe(
      'old changed',
    );
  });

  it('does not keep a failed load that was changed', async () => {
    let fail: (error: Error) => void = () => undefined;
    const failed = cache.get(
      'anya',
      start,
      () => new Promise<string>((_resolve, reject) => (fail = reject)),
    );
    cache.update('anya', (value) => `${value} changed`);
    fail(new Error('unavailable'));
    await expect(failed).rejects.toThrow('unavailable');

    expect(await cache.get('anya', start, () => Promise.resolve('ok'))).toBe(
      'ok',
    );
  });

  it('has nothing to change for an unknown key', async () => {
    cache.update('anya', (value) => `${value} changed`);

    expect(await cache.get('anya', start, () => Promise.resolve('new'))).toBe(
      'new',
    );
  });
});
