import { sign } from 'node:crypto';
import { Clock } from '../booking/public/clock';
import { ApnsKey } from './apns-key';

const TEAM_ID = '78HWZYA4DR';
const KEPT_MS = 40 * 60_000;

export class ApnsToken {
  private issued: { token: string; at: number } | null = null;

  constructor(
    private readonly key: ApnsKey,
    private readonly clock: Clock,
  ) {}

  current(): string {
    const now = this.clock.now().getTime();

    if (this.issued === null || now - this.issued.at >= KEPT_MS) {
      this.issued = { token: this.issue(now), at: now };
    }
    return this.issued.token;
  }

  private issue(now: number): string {
    const { keyId, key } = this.key;
    const header = encoded({ alg: 'ES256', kid: keyId });
    const claims = encoded({ iss: TEAM_ID, iat: Math.floor(now / 1000) });
    const signature = sign('sha256', Buffer.from(`${header}.${claims}`), {
      key,
      dsaEncoding: 'ieee-p1363',
    });

    return `${header}.${claims}.${signature.toString('base64url')}`;
  }
}

function encoded(value: object): string {
  return Buffer.from(JSON.stringify(value)).toString('base64url');
}
