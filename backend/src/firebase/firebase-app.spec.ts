import { createFirebaseApp } from './firebase-app';

describe('createFirebaseApp', () => {
  it('refuses to start without the service account', () => {
    expect(() => createFirebaseApp({})).toThrow(
      'FIREBASE_SERVICE_ACCOUNT is missing',
    );
  });

  it('refuses to start with a service account that is not JSON', () => {
    expect(() =>
      createFirebaseApp({ FIREBASE_SERVICE_ACCOUNT: 'nope' }),
    ).toThrow('FIREBASE_SERVICE_ACCOUNT is not valid JSON');
  });
});
