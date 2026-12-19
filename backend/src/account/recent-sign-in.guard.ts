import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { VerifiedUser } from '../auth/token-verifier';

export const RECENT_SIGN_IN_SECONDS = 300;

@Injectable()
export class RecentSignInGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const { user } = context
      .switchToHttp()
      .getRequest<{ user: VerifiedUser }>();
    const age = Date.now() / 1000 - user.authTime;
    if (age > RECENT_SIGN_IN_SECONDS) {
      throw new UnauthorizedException();
    }
    return true;
  }
}
