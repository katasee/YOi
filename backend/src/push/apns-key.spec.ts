import { generateKeyPairSync } from 'node:crypto';
import { apnsKey } from './apns-key';

function pem(namedCurve: string): string {
  return generateKeyPairSync('ec', { namedCurve })
    .privateKey.export({ type: 'pkcs8', format: 'pem' })
    .toString();
}

describe('apnsKey', () => {
  const valid = pem('P-256');

  it('is absent when neither variable is set', () => {
    expect(apnsKey({})).toBeNull();
  });

  it.each([
    ['as a file', valid],
    ['on one line', valid.replaceAll('\n', '\\n')],
  ])('reads a key pasted %s', (_, value) => {
    const key = apnsKey({ APNS_KEY: value, APNS_KEY_ID: 'KEY1234567' });

    expect(key?.keyId).toBe('KEY1234567');
    expect(key?.key.type).toBe('private');
  });

  it.each([[{ APNS_KEY: valid }], [{ APNS_KEY_ID: 'KEY1234567' }]])(
    'refuses one variable without the other',
    (env) => {
      expect(() => apnsKey(env)).toThrow(
        'APNS_KEY and APNS_KEY_ID must be set together',
      );
    },
  );

  it.each([
    ['a broken key', 'secret-text'],
    ['a key of another kind', pem('P-384')],
  ])('refuses %s without quoting it', (_, value) => {
    expect(() => apnsKey({ APNS_KEY: value, APNS_KEY_ID: 'K' })).toThrow(
      /^APNS_KEY is not a valid key$/,
    );
  });
});
