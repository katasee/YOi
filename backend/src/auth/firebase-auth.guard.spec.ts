import {
  ExecutionContext,
  Logger,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { FirebaseAuthGuard } from './firebase-auth.guard';
import { Public } from './public.decorator';
import {
  TokenVerifier,
  VerifiedToken,
  VerifierUnavailableError,
} from './token-verifier';

class FakeVerifier implements TokenVerifier {
  verify(token: string): Promise<VerifiedToken> {
    switch (token) {
      case 'good':
        return Promise.resolve({
          uid: 'u1',
          email: 'a@b.c',
          emailVerified: true,
          authTime: 1700000000,
        });
      case 'unverified':
        return Promise.resolve({
          uid: 'u2',
          email: 'x@y.z',
          emailVerified: false,
          authTime: 1700000000,
        });
      case 'boom':
        return Promise.reject(
          new VerifierUnavailableError('app/network-error'),
        );
      default:
        return Promise.reject(new Error('auth/argument-error'));
    }
  }
}

class Routes {}

const openRoute = () => undefined;
const closedRoute = () => undefined;
Public()(openRoute);

interface FakeRequest {
  headers: { authorization?: string };
  user?: unknown;
}

function context(request: FakeRequest, isPublic = false): ExecutionContext {
  return {
    getHandler: () => (isPublic ? openRoute : closedRoute),
    getClass: () => Routes,
    switchToHttp: () => ({ getRequest: () => request }),
  } as unknown as ExecutionContext;
}

describe('FirebaseAuthGuard', () => {
  const guard = new FirebaseAuthGuard(new FakeVerifier(), new Reflector());

  function check(authorization?: string) {
    return guard.canActivate(context({ headers: { authorization } }));
  }

  afterEach(() => jest.restoreAllMocks());

  it('lets a public route through without a header', async () => {
    await expect(
      guard.canActivate(context({ headers: {} }, true)),
    ).resolves.toBe(true);
  });

  it('rejects a request without a header', async () => {
    await expect(check()).rejects.toThrow(UnauthorizedException);
  });

  it.each(['Basic good', 'Bearer ', 'Bearer  good', 'Bearer', 'good'])(
    'rejects the malformed header "%s"',
    async (header) => {
      await expect(check(header)).rejects.toThrow(UnauthorizedException);
    },
  );

  it('accepts a lowercase scheme', async () => {
    await expect(check('bearer good')).resolves.toBe(true);
  });

  it('rejects a token the verifier refuses', async () => {
    await expect(check('Bearer bad')).rejects.toThrow(UnauthorizedException);
  });

  it('rejects a token with an unverified email', async () => {
    await expect(check('Bearer unverified')).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('turns a refused token into 401 and logs it without the token', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();

    await expect(check('Bearer bad')).rejects.toThrow(UnauthorizedException);

    expect(warn).toHaveBeenCalled();
    expect(JSON.stringify(warn.mock.calls)).not.toContain('bad');
  });

  it('answers 503 when the verifier is unavailable, without logging the token', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();

    await expect(check('Bearer boom')).rejects.toThrow(
      ServiceUnavailableException,
    );

    expect(JSON.stringify(warn.mock.calls)).toContain('app/network-error');
    expect(JSON.stringify(warn.mock.calls)).not.toContain('boom');
  });

  it('puts the verified user on the request', async () => {
    const request: FakeRequest = { headers: { authorization: 'Bearer good' } };

    await expect(guard.canActivate(context(request))).resolves.toBe(true);

    expect(request.user).toEqual({
      uid: 'u1',
      email: 'a@b.c',
      authTime: 1700000000,
    });
  });
});
