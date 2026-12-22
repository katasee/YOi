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
    country: lang === 'uk' ? '+380' : '+48',
    phone: '',
    messengers: [],
    consent: false,
    website: '',
  };
}

/**
 * @param {string} text
 * @param {Country} country
 * @returns {string}
 */
export function formatPhoneInput(text, country) {
  const digits = nationalDigits(text, country);
  const parts = [];
  let start = 0;

  for (const length of COUNTRIES[country].groups) {
    if (start < digits.length) {
      parts.push(digits.slice(start, start + length));
    }
    start += length;
  }
  return parts.join(' ');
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
          phone: form.country + nationalDigits(form.phone, form.country),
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
    return nationalDigits(form.phone, form.country).length === NATIONAL_LENGTH;
  }
  const allowed = HANDLE_CHARACTER[form.network];

  return [...form.handle].some((character) => allowed.test(character));
}

/**
 * @param {string} text
 * @param {Country} country
 * @returns {string}
 */
function nationalDigits(text, country) {
  let digits = text.replace(/\D/g, '');
  const code = country.slice(1);
  const { trunkPrefix } = COUNTRIES[country];

  if (digits.length > NATIONAL_LENGTH && digits.startsWith(code)) {
    digits = digits.slice(code.length);
  }
  if (trunkPrefix !== undefined && digits.startsWith(trunkPrefix)) {
    digits = digits.slice(trunkPrefix.length);
  }
  return digits.slice(0, NATIONAL_LENGTH);
}
