import {
  CanActivate,
  ExecutionContext,
  Inject,
  Injectable,
  Logger,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC } from './public.decorator';
import {
  TOKEN_VERIFIER,
  VerifiedToken,
  type TokenVerifier,
  VerifiedUser,
  VerifierUnavailableError,
} from './token-verifier';

interface AuthenticatedRequest {
  headers: { authorization?: string };
  user?: VerifiedUser;
}

@Injectable()
export class FirebaseAuthGuard implements CanActivate {
  private readonly logger = new Logger(FirebaseAuthGuard.name);

  constructor(
    @Inject(TOKEN_VERIFIER) private readonly verifier: TokenVerifier,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const token = bearerToken(request.headers.authorization);
    if (token === undefined) {
      throw new UnauthorizedException();
    }

    const verified = await this.verify(token);
    if (!verified.emailVerified) {
      throw new UnauthorizedException();
    }

    request.user = {
      uid: verified.uid,
      email: verified.email,
      authTime: verified.authTime,
    };
    return true;
  }

  private async verify(token: string): Promise<VerifiedToken> {
    try {
      return await this.verifier.verify(token);
    } catch (error) {
      if (error instanceof VerifierUnavailableError) {
        this.logger.warn(error.message);
        throw new ServiceUnavailableException();
      }
      this.logger.warn(`Token rejected: ${errorKind(error)}`);
      throw new UnauthorizedException();
    }
  }
}

function bearerToken(header: string | undefined): string | undefined {
  const parts = header?.split(' ');
  if (parts?.length !== 2) {
    return undefined;
  }
  const [scheme, token] = parts;
  return scheme.toLowerCase() === 'bearer' && token !== '' ? token : undefined;
}

function errorKind(error: unknown): string {
  if (typeof error === 'object' && error !== null && 'code' in error) {
    return String(error.code);
  }
  return error instanceof Error ? error.name : typeof error;
}
