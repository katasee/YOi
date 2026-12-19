import { AccountStore } from '../src/account/account-store';

export class FakeAccountStore implements AccountStore {
  readonly deletedUids: string[] = [];

  deleteUserData(uid: string): Promise<void> {
    this.deletedUids.push(uid);
    return Promise.resolve();
  }
}
