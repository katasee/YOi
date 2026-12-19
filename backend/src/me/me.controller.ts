import { Controller, Get } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import type { VerifiedUser } from '../auth/token-verifier';

@Controller('me')
export class MeController {
  @Get()
  me(@CurrentUser() user: VerifiedUser): Pick<VerifiedUser, 'uid' | 'email'> {
    return { uid: user.uid, email: user.email };
  }
}
