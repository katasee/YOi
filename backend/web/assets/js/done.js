import { button, el } from './dom.js';
import { dayTitle, formatPrice, formatTime } from './format.js';
import { icon } from './icons.js';
import { NETWORK_NAMES, socialLinks } from './links.js';
import { summaryLine } from './view.js';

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
export function doneCard(booked, master, currency, locale, actions) {
  const { strings } = locale;
  const root = el('section', 'done');
  const mark = el('div', 'done-mark');
  mark.append(icon('check'));
  const again = button('again', actions.bookAgain);
  again.textContent = strings.bookAgain;
  root.append(
    mark,
    el('h1', 'name', strings.doneTitle),
    el('p', 'hint', strings.doneSeen(master.displayName)),
    bookedSummary(booked, master, currency, locale),
    ...links(master, locale, actions),
    el('p', 'hint', strings.changeHint),
    again,
  );

  return root;
}

/**
 * @param {Booked} booked
 * @param {Master} master
 * @param {string} currency
 * @param {Locale} locale
 * @returns {HTMLElement}
 */
function bookedSummary(booked, master, currency, { lang, strings }) {
  const root = el('div', 'card done-summary');
  const when = `${dayTitle(booked.date, lang)}, ${formatTime(booked.time, lang)}`;
  root.append(
    summaryLine(strings.summaryService, booked.serviceName),
    summaryLine(strings.summaryWhen, when),
    summaryLine(
      strings.price,
      formatPrice(booked.servicePrice, currency, lang),
    ),
  );
  if (master.address) {
    root.append(summaryLine(strings.address, master.address));
  }
  return root;
}

/**
 * @param {Master} master
 * @param {Locale} locale
 * @param {DoneActions} actions
 * @returns {HTMLElement[]}
 */
function links(master, { strings }, actions) {
  const calendar = button('cta', actions.addToCalendar);
  calendar.textContent = strings.addToCalendar;
  const social = socialLinks(master.socials)[0];
  if (social === undefined) {
    return [calendar];
  }
  const write = /** @type {HTMLAnchorElement} */ (el('a', 'ghost raised'));
  write.href = social.href;
  write.target = '_blank';
  write.rel = 'noopener';
  write.append(
    icon(social.network),
    strings.writeIn(NETWORK_NAMES[social.network]),
  );

  return [calendar, write];
}
