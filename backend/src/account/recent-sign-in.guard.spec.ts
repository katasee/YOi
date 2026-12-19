import { ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { RecentSignInGuard } from './recent-sign-in.guard';

const now = 1_800_000_000;

function context(authTime: number): ExecutionContext {
  return {
    switchToHttp: () => ({
      getRequest: () => ({ user: { uid: 'u1', authTime } }),
    }),
  } as unknown as ExecutionContext;
}

describe('RecentSignInGuard', () => {
  const guard = new RecentSignInGuard();

  beforeEach(() => jest.spyOn(Date, 'now').mockReturnValue(now * 1000));

  afterEach(() => jest.restoreAllMocks());

  it('lets a sign-in exactly five minutes old through', () => {
    expect(guard.canActivate(context(now - 300))).toBe(true);
  });

  it('refuses a sign-in older than five minutes', () => {
    expect(() => guard.canActivate(context(now - 301))).toThrow(
      UnauthorizedException,
    );
  });

  it('lets a sign-in from a clock running ahead through', () => {
    expect(guard.canActivate(context(now + 60))).toBe(true);
  });
});
