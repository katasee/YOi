import { App, cert, initializeApp, ServiceAccount } from 'firebase-admin/app';

export const FIREBASE_APP = Symbol('FIREBASE_APP');

export function createFirebaseApp(env: NodeJS.ProcessEnv): App {
  const json = env.FIREBASE_SERVICE_ACCOUNT;
  if (!json) {
    throw new Error('FIREBASE_SERVICE_ACCOUNT is missing');
  }
  return initializeApp({ credential: cert(parseServiceAccount(json)) });
}

function parseServiceAccount(json: string): ServiceAccount {
  try {
    return JSON.parse(json) as ServiceAccount;
  } catch {
    throw new Error('FIREBASE_SERVICE_ACCOUNT is not valid JSON');
  }
}
