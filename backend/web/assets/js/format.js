const UTC = 'UTC';

/**
 * @param {number} price
 * @param {string} currency
 * @param {string} lang
 * @returns {string}
 */
export function formatPrice(price, currency, lang) {
  return new Intl.NumberFormat(lang, {
    style: 'currency',
    currency,
    maximumFractionDigits: 0,
  }).format(price);
}

/**
 * @param {string} time
 * @param {string} lang
 * @returns {string}
 */
export function formatTime(time, lang) {
  const [hour, minute] = time.split(':').map(Number);
  const moment = new Date(Date.UTC(2000, 0, 1, hour, minute));

  return new Intl.DateTimeFormat(lang, {
    timeStyle: 'short',
    timeZone: UTC,
  }).format(moment);
}

/**
 * @param {string} month
 * @param {string} lang
 * @returns {string}
 */
export function monthTitle(month, lang) {
  const date = utcDate(`${month}-01`);
  const name = new Intl.DateTimeFormat(lang, {
    month: 'long',
    timeZone: UTC,
  }).format(date);

  return `${capitalized(name, lang)} ${date.getUTCFullYear()}`;
}

/**
 * @param {string} date
 * @param {string} lang
 * @returns {string}
 */
export function dayTitle(date, lang) {
  return new Intl.DateTimeFormat(lang, {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    timeZone: UTC,
  }).format(utcDate(date));
}

/**
 * @param {string} lang
 * @returns {string[]}
 */
export function weekdayNames(lang) {
  const format = new Intl.DateTimeFormat(lang, {
    weekday: 'short',
    timeZone: UTC,
  });

  return Array.from({ length: 7 }, (_, index) => {
    const name = format.format(new Date(Date.UTC(2024, 0, 1 + index)));

    return capitalized(name.replace(/\.$/, ''), lang);
  });
}

/**
 * @param {string} date
 * @returns {Date}
 */
function utcDate(date) {
  const [year, month, day] = date.split('-').map(Number);

  return new Date(Date.UTC(year, month - 1, day));
}

/**
 * @param {string} text
 * @param {string} lang
 * @returns {string}
 */
function capitalized(text, lang) {
  return text.charAt(0).toLocaleUpperCase(lang) + text.slice(1);
}
