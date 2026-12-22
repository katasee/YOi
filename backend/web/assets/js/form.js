/**
 * @typedef {'instagram' | 'telegram' | 'phone'} ContactWay
 * @typedef {'+48' | '+380'} Country
 * @typedef {'whatsapp' | 'viber' | 'telegram'} Messenger
 * @typedef {{ name: string, network: ContactWay, handle: string, country: Country, phone: string, messengers: Messenger[], consent: boolean, website: string }} Form
 * @typedef {'name' | 'contact' | 'messenger' | 'consent'} Detail
 */

/** @type {Record<Country, { trunkPrefix?: string, groups: number[] }>} */
const COUNTRIES = {
  '+48': { groups: [3, 3, 3] },
  '+380': { trunkPrefix: '0', groups: [2, 3, 2, 2] },
};

const NATIONAL_LENGTH = 9;

const INTERNATIONAL_LENGTH = 15;

const NATIONAL_NUMBER = /^[1-9]\d{8}$/;

const HANDLE_CHARACTER = {
  instagram: /[a-z0-9._]/i,
  telegram: /[a-z0-9_]/i,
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
  if (!hasContact(form)) {
    return 'contact';
  }
  if (form.network === 'phone' && form.messengers.length === 0) {
    return 'messenger';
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
    consent: true,
    website: form.website,
  };
}

/**
 * @param {Form} form
 * @returns {boolean}
 */
function hasContact(form) {
  if (form.network === 'phone') {
    return NATIONAL_NUMBER.test(form.phone.replaceAll(' ', ''));
  }
  const allowed = HANDLE_CHARACTER[form.network];

  return [...form.handle].some((character) => allowed.test(character));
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
