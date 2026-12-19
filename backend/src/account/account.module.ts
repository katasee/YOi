import { Module } from '@nestjs/common';
import { AccountController } from './account.controller';
import { ACCOUNT_STORE } from './account-store';
import { FirestoreAccountStore } from './firestore-account-store';

@Module({
  controllers: [AccountController],
  providers: [{ provide: ACCOUNT_STORE, useClass: FirestoreAccountStore }],
})
export class AccountModule {}
