/**
 * @typedef {'instagram' | 'telegram' | 'phone'} ContactWay
 * @typedef {'+48' | '+380'} Country
 * @typedef {'whatsapp' | 'viber' | 'telegram'} Messenger
 * @typedef {{ name: string, network: ContactWay, handle: string, country: Country, phone: string, messengers: Messenger[], consent: boolean, website: string }} Form
 * @typedef {'name' | 'contact' | 'handle' | 'phone' | 'messenger' | 'consent'} Detail
 */

/** @type {Record<Country, { trunkPrefix?: string, groups: number[], placeholder: string }>} */
export const COUNTRIES = {
  '+48': { groups: [3, 3, 3], placeholder: '600 123 456' },
  '+380': {
    trunkPrefix: '0',
    groups: [2, 3, 2, 2],
    placeholder: '50 123 45 67',
  },
};

const NATIONAL_LENGTH = 9;

const INTERNATIONAL_LENGTH = 15;

const NATIONAL_NUMBER = /^[1-9]\d{8}$/;

const HANDLE = {
  instagram: /^[a-z0-9._]{1,30}$/i,
  telegram: /^[a-z0-9_]{1,32}$/i,
};

const PROFILE_LINK = {
  instagram: /^(https?:\/\/)?(www\.)?instagram\.com\/([^/?]+).*$/i,
  telegram: /^(https?:\/\/)?(www\.)?(?:t|telegram)\.me\/([^/?]+).*$/i,
};

/**
 * @param {import('./strings.js').Language} lang
 * @returns {Form}
 */
export function emptyForm(lang) {
  return {
    name: '',
    network: 'instagram',
    handle: '',
    country: defaultCountry(lang),
    phone: '',
    messengers: [],
    consent: false,
    website: '',
  };
}

/**
 * @param {import('./strings.js').Language} lang
 * @returns {Country}
 */
export function defaultCountry(lang) {
  return lang === 'uk' ? '+380' : '+48';
}

/**
 * @param {string} text
 * @param {Country} country
 * @returns {{ country: Country, phone: string }}
 */
export function readPhoneInput(text, country) {
  const typed = text.replace(/[^\d+]/g, '').replace(/^00/, '+');
  const digits = typed.replace(/\D/g, '');
  const countries = /** @type {Country[]} */ (Object.keys(COUNTRIES));
  const coded = countries.find((candidate) =>
    typed.startsWith('+')
      ? typed.startsWith(candidate)
      : `+${digits}`.startsWith(candidate) &&
        digits.length === candidate.length - 1 + NATIONAL_LENGTH,
  );

  if (coded !== undefined) {
    const national = digits.slice(coded.length - 1);
    return { country: coded, phone: groupedNumber(national, coded) };
  }
  if (typed.startsWith('+')) {
    return { country, phone: `+${digits.slice(0, INTERNATIONAL_LENGTH)}` };
  }
  return { country, phone: groupedNumber(digits, country) };
}

/**
 * @param {string} text
 * @param {number} digitsAfter
 * @returns {number}
 */
export function caretPosition(text, digitsAfter) {
  let position = text.length;
  let left = digitsAfter;

  while (left > 0 && position > 0) {
    position -= 1;
    if (text[position] !== ' ') {
      left -= 1;
    }
  }
  return text[position - 1] === ' ' ? position - 1 : position;
}

/**
 * @param {Form} form
 * @returns {Detail | null}
 */
export function missingDetail(form) {
  if (form.name.trim() === '') {
    return 'name';
  }
  const missing =
    form.network === 'phone'
      ? missingPhoneDetail(form)
      : missingHandleDetail(form.handle, form.network);

  if (missing !== null) {
    return missing;
  }
  return form.consent ? null : 'consent';
}

/**
 * @param {Form} form
 * @param {string} slotId
 * @param {string} serviceId
 */
export function bookingBody(form, slotId, serviceId) {
  const contact =
    form.network === 'phone'
      ? {
          phone: form.country + form.phone.replaceAll(' ', ''),
          messengers: form.messengers,
        }
      : { network: form.network, handle: form.handle };

  return {
    slotId,
    serviceId,
    name: form.name.trim(),
    contact,
    consent: form.consent,
    website: form.website,
  };
}

/**
 * @param {string} text
 * @param {'instagram' | 'telegram'} network
 * @returns {boolean}
 */
export function isHandle(text, network) {
  const handle = text
    .trim()
    .replace(PROFILE_LINK[network], '$3')
    .replace(/^@/, '');

  return HANDLE[network].test(handle);
}

/**
 * @param {Form} form
 * @returns {Detail | null}
 */
function missingPhoneDetail({ phone, messengers }) {
  if (phone === '') {
    return 'contact';
  }
  if (!NATIONAL_NUMBER.test(phone.replaceAll(' ', ''))) {
    return 'phone';
  }
  return messengers.length === 0 ? 'messenger' : null;
}

/**
 * @param {string} handle
 * @param {'instagram' | 'telegram'} network
 * @returns {Detail | null}
 */
function missingHandleDetail(handle, network) {
  if (/^[\s@]*$/.test(handle)) {
    return 'contact';
  }
  return isHandle(handle, network) ? null : 'handle';
}

/**
 * @param {string} digits
 * @param {Country} country
 * @returns {string}
 */
function groupedNumber(digits, country) {
  const { trunkPrefix, groups } = COUNTRIES[country];
  const hasTrunk = trunkPrefix !== undefined && digits.startsWith(trunkPrefix);
  let rest = digits.slice(hasTrunk ? trunkPrefix.length : 0);
  const parts = [];

  if (rest.length > NATIONAL_LENGTH) {
    return digits.slice(0, INTERNATIONAL_LENGTH);
  }
  for (const length of groups) {
    parts.push(rest.slice(0, length));
    rest = rest.slice(length);
  }
  return parts.filter((part) => part !== '').join(' ');
}
