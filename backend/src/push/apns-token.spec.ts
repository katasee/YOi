import { generateKeyPairSync, verify } from 'node:crypto';
import { ApnsToken } from './apns-token';

const MINUTE = 60_000;
const start = new Date('2026-12-28T10:00:00Z');

describe('ApnsToken', () => {
  const { privateKey, publicKey } = generateKeyPairSync('ec', {
    namedCurve: 'P-256',
  });
  let now: Date;
  let token: ApnsToken;

  beforeEach(() => {
    now = start;
    token = new ApnsToken(
      { keyId: 'KEY1234567', key: privateKey },
      { now: () => now },
    );
  });

  function decoded(part: string): unknown {
    return JSON.parse(Buffer.from(part, 'base64url').toString());
  }

  it('is signed with the key and names the team', () => {
    const [header, claims, signature] = token.current().split('.');

    expect(decoded(header)).toEqual({ alg: 'ES256', kid: 'KEY1234567' });
    expect(decoded(claims)).toEqual({
      iss: '78HWZYA4DR',
      iat: start.getTime() / 1000,
    });
    expect(
      verify(
        'sha256',
        Buffer.from(`${header}.${claims}`),
        { key: publicKey, dsaEncoding: 'ieee-p1363' },
        Buffer.from(signature, 'base64url'),
      ),
    ).toBe(true);
  });

  it('is kept for 40 minutes, then renewed', () => {
    const first = token.current();

    now = new Date(start.getTime() + 39 * MINUTE);
    expect(token.current()).toBe(first);

    now = new Date(start.getTime() + 41 * MINUTE);
    expect(token.current()).not.toBe(first);
  });
});
