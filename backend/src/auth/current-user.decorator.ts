import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import { VerifiedUser } from './token-verifier';

export const CurrentUser = createParamDecorator(
  (_data: unknown, context: ExecutionContext): VerifiedUser =>
    context.switchToHttp().getRequest<{ user: VerifiedUser }>().user,
);
