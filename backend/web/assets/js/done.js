import { button, el, summaryLine } from './dom.js';
import { dayTitle, formatPrice, formatTime } from './format.js';
import { icon } from './icons.js';
import { mapLink, socialButtons } from './view.js';

/**
 * @typedef {import('./outcome.js').Booked} Booked
 * @typedef {import('./view.js').Locale} Locale
 * @typedef {import('./view.js').Master} Master
 * @typedef {{ addToCalendar: () => void, bookAgain: () => void }} DoneActions
 */

/**
 * @param {Booked} booked
 * @param {Master} master
 * @param {string} currency
 * @param {Locale} locale
 * @param {DoneActions} actions
 * @returns {HTMLElement}
 */
export function doneScreen(booked, master, currency, locale, actions) {
  const again = button('ghost raised', actions.bookAgain);
  again.textContent = locale.strings.bookAgain;
  const root = el('div', 'done');
  root.append(
    confirmation(booked, master, currency, locale, actions),
    plansChanged(master, locale),
    again,
  );

  return root;
}

/**
 * @param {Booked} booked
 * @param {Master} master
 * @param {string} currency
 * @param {Locale} locale
 * @param {DoneActions} actions
 * @returns {HTMLElement}
 */
function confirmation(booked, master, currency, locale, actions) {
  const { lang, strings } = locale;
  const root = el('section', 'card');
  const mark = el('span', 'done-mark');
  mark.append(icon('check'));
  const when = `${dayTitle(booked.date, lang)}, ${formatTime(booked.time, lang)}`;
  const calendar = button('cta', actions.addToCalendar);
  calendar.textContent = strings.addToCalendar;
  root.append(
    mark,
    titled('done-title', strings.doneTitle, strings.doneSeen(master.displayName)),
    summaryLine(strings.summaryService, booked.serviceName),
    summaryLine(strings.summaryWhen, when),
    summaryLine(
      strings.price,
      formatPrice(booked.servicePrice, currency, lang),
    ),
    ...(master.address ? [addressLine(master.address, strings)] : []),
    calendar,
  );

  return root;
}

/**
 * @param {string} address
 * @param {Locale['strings']} strings
 * @returns {HTMLElement}
 */
function addressLine(address, strings) {
  const root = summaryLine(strings.address, address);
  root.lastElementChild?.append(el('br'), mapLink(address, strings));

  return root;
}

/**
 * @param {Master} master
 * @param {Locale} locale
 * @returns {HTMLElement}
 */
function plansChanged(master, { strings }) {
  const root = el('section', 'card');
  root.append(
    titled('h2', strings.plansChanged, strings.changeHint),
    ...socialButtons(master.socials),
  );

  return root;
}

/**
 * @param {string} className
 * @param {string} title
 * @param {string} hint
 * @returns {HTMLElement}
 */
function titled(className, title, hint) {
  const root = el('div', 'titled');
  root.append(el('h2', className, title), el('p', 'hint', hint));

  return root;
}
