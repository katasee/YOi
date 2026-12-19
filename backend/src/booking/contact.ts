export type Network = 'instagram' | 'telegram';

export type Messenger = 'whatsapp' | 'viber' | 'telegram';

const PROFILE_HOSTS: Record<Network, string[]> = {
  instagram: ['instagram.com/'],
  telegram: ['telegram.me/', 't.me/'],
};

const HANDLE_CHARACTER: Record<Network, RegExp> = {
  instagram: /[a-z0-9._]/,
  telegram: /[a-z0-9_]/,
};

const HANDLE_MAX_LENGTH: Record<Network, number> = {
  instagram: 30,
  telegram: 32,
};

export function normalizeHandle(text: string, network: Network): string {
  const handle = profileHandle(text, PROFILE_HOSTS[network]) ?? text;
  const allowed = [...handle.toLowerCase()]
    .filter((character) => HANDLE_CHARACTER[network].test(character))
    .join('');

  return allowed.slice(0, HANDLE_MAX_LENGTH[network]);
}

function profileHandle(text: string, hosts: string[]): string | null {
  const lowered = text.toLowerCase();

  for (const host of hosts) {
    const index = lowered.indexOf(host);

    if (index >= 0) {
      const path = lowered.slice(index + host.length).split(/[/?]/);

      return path.find((part) => part.length > 0) ?? '';
    }
  }

  return null;
}

interface PhoneCountry {
  code: string;
  trunkPrefix?: string;
}

const PHONE_COUNTRIES: PhoneCountry[] = [
  { code: '+48' },
  { code: '+380', trunkPrefix: '0' },
];

const NATIONAL_LENGTH = 9;

export function canonicalPhone(text: string): string | null {
  const digits = text.replace(/\D/g, '');

  for (const country of PHONE_COUNTRIES) {
    const national = nationalDigits(digits, country);

    if (national !== null) {
      return country.code + national;
    }
  }

  return null;
}

function nationalDigits(digits: string, country: PhoneCountry): string | null {
  const prefixes = [country.code.slice(1), country.trunkPrefix];

  for (const prefix of prefixes) {
    if (
      prefix !== undefined &&
      digits.length === prefix.length + NATIONAL_LENGTH &&
      digits.startsWith(prefix)
    ) {
      return digits.slice(prefix.length);
    }
  }

  return null;
}
