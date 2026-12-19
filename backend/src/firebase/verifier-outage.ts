const REJECTION_CODES = new Set([
  'auth/id-token-expired',
  'auth/id-token-revoked',
  'auth/user-disabled',
  'auth/user-not-found',
  'auth/argument-error',
]);

const KEY_FETCH_PREFIXES = [
  'Error fetching public keys for Google certs:',
  'Error fetching Json Web Keys:',
  'Error while making request:',
];

export function isVerifierOutage(error: unknown): boolean {
  const code = errorCode(error);
  if (code === undefined || !REJECTION_CODES.has(code)) {
    return true;
  }
  return (
    code === 'auth/argument-error' &&
    KEY_FETCH_PREFIXES.some((prefix) => errorMessage(error).startsWith(prefix))
  );
}

export function errorCode(error: unknown): string | undefined {
  if (typeof error === 'object' && error !== null && 'code' in error) {
    return String(error.code);
  }
  return undefined;
}

function errorMessage(error: unknown): string {
  return error instanceof Error ? error.message : '';
}
