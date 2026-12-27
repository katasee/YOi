import { createPrivateKey, KeyObject } from 'node:crypto';

export interface ApnsKey {
  keyId: string;
  key: KeyObject;
}

export function apnsKey(env: NodeJS.ProcessEnv): ApnsKey | null {
  const { APNS_KEY: pem, APNS_KEY_ID: keyId } = env;

  if (!pem && !keyId) {
    return null;
  }
  if (!pem || !keyId) {
    throw new Error('APNS_KEY and APNS_KEY_ID must be set together');
  }
  return { keyId, key: parseKey(pem) };
}

function parseKey(pem: string): KeyObject {
  const key = readKey(pem.replaceAll('\\n', '\n'));

  if (key?.asymmetricKeyDetails?.namedCurve !== 'prime256v1') {
    throw new Error('APNS_KEY is not a valid key');
  }
  return key;
}

function readKey(pem: string): KeyObject | null {
  try {
    return createPrivateKey(pem);
  } catch {
    return null;
  }
}
