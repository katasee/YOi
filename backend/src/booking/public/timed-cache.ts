interface Entry<T> {
  value: Promise<T>;
  expiresAt: number;
}

export class TimedCache<T> {
  private readonly entries = new Map<string, Entry<T>>();

  constructor(private readonly lifetimeMs: number) {}

  get(key: string, now: Date, load: () => Promise<T>): Promise<T> {
    this.deleteExpired(now.getTime());
    const kept = this.entries.get(key);

    if (kept !== undefined) {
      return kept.value;
    }
    const entry = { value: load(), expiresAt: now.getTime() + this.lifetimeMs };
    this.entries.set(key, entry);
    entry.value.catch(() => this.deleteEntry(key, entry));
    return entry.value;
  }

  update(key: string, change: (value: T) => T): void {
    const entry = this.entries.get(key);

    if (entry !== undefined) {
      entry.value = entry.value.then(change);
      entry.value.catch(() => this.deleteEntry(key, entry));
    }
  }

  async deleteIf(key: string, isStale: (value: T) => boolean): Promise<void> {
    const entry = this.entries.get(key);
    const value = await entry?.value.catch(() => undefined);

    if (entry !== undefined && value !== undefined && isStale(value)) {
      this.deleteEntry(key, entry);
    }
  }

  delete(key: string): void {
    this.entries.delete(key);
  }

  private deleteEntry(key: string, entry: Entry<T>): void {
    if (this.entries.get(key) === entry) {
      this.entries.delete(key);
    }
  }

  private deleteExpired(now: number): void {
    this.entries.forEach(({ expiresAt }, key) => {
      if (expiresAt <= now) {
        this.entries.delete(key);
      }
    });
  }
}
