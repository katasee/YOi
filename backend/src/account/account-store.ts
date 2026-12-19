export interface AccountStore {
  deleteUserData(uid: string): Promise<void>;
}

export const ACCOUNT_STORE = Symbol('ACCOUNT_STORE');
