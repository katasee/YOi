import { monthCells, windowMonths } from './calendar.js';
import { button, el, externalLink, stepTitle, summaryLine } from './dom.js';
import { missingDetail } from './form.js';
import {
  dayTitle,
  formatPrice,
  formatTime,
  monthTitle,
  weekdayNames,
} from './format.js';
import { icon } from './icons.js';
import { initials, mapsUrl, NETWORK_NAMES, socialLinks } from './links.js';
import { LANGUAGE_NAMES } from './strings.js';
import { bookingSummary } from './summary.js';
import { dayParts } from './times.js';

/**
 * @typedef {import('./links.js').Socials} Socials
 * @typedef {{ displayName: string, specialty?: string, about?: string, address?: string, socials?: Socials }} Master
 * @typedef {{ id: string, name: string, price: number, emoji?: string }} Service
 * @typedef {{ id: string, date: string, time: string }} Window
 * @typedef {{ status: 'closed', master: Master } | { status: 'open', master: Master, currency: string, services: Service[], windows: Window[], today: string }} Offer
 * @typedef {{ serviceId: string | null, isPickingService: boolean, month: string | null, date: string | null, windowId: string | null, isPickingTime: boolean }} Picks
 * @typedef {import('./form.js').Form} Form
 * @typedef {import('./outcome.js').InvalidField} InvalidField
 * @typedef {'taken' | 'serviceGone' | 'maybeBooked' | 'tooMany' | 'failed' | 'noAnswer' | InvalidField} Problem
 * @typedef {{ isSending: boolean, problem: Problem | null, unsureWindowIds: string[] }} Sending
 * @typedef {{ previous: string | null, next: string | null }} MonthNeighbours
 * @typedef {{ pickService: (id: string) => void, changeService: () => void, pickDay: (date: string) => void, pickWindow: (id: string) => void, changeTime: () => void, showMonth: (month: string) => void }} Actions
 * @typedef {typeof import('./strings.js').STRINGS.en} Strings
 * @typedef {import('./strings.js').Language} Language
 * @typedef {{ lang: Language, strings: Strings }} Locale
 */

const SITE = 'https://getyoi.app';
const LOGO = new URL('../img/logo.png', import.meta.url).href;

const MISSING_HINTS = /** @type {const} */ ({
  service: 'missingService',
  time: 'missingTime',
  name: 'missingName',
  contact: 'missingContact',
  handle: 'invalidHandle',
  phone: 'invalidPhone',
  messenger: 'missingMessenger',
  consent: 'missingConsent',
});

const SEND_PROBLEMS = /** @type {const} */ ({
  tooMany: 'tooMany',
  failed: 'bookFailed',
  noAnswer: 'noAnswer',
});

/** @typedef {keyof typeof SEND_PROBLEMS} SendProblem */

/**
 * @param {Master} master
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
export function header(master, strings) {
  const root = masterHeader(master);
  const details = el('div', 'details');
  if (master.about) {
    details.append(el('p', 'about', master.about));
  }
  if (master.address) {
    details.append(address(master.address, strings));
  }
  if (details.childElementCount > 0) {
    root.append(details);
  }

  root.append(
    ...socialButtons(master.socials),
    el('span', 'badge', strings.noSignUp),
  );
  return root;
}

/**
 * @param {Master} master
 * @returns {HTMLElement}
 */
export function masterHeader(master) {
  const root = el('header', 'header');
  const who = el('div', 'who');
  const names = el('div');
  names.append(el('h1', 'name', master.displayName));
  if (master.specialty) {
    names.append(el('p', 'specialty', master.specialty));
  }
  who.append(el('div', 'photo', initials(master.displayName)), names);
  root.append(who);

  return root;
}

/**
 * @param {Socials} [socials]
 * @returns {HTMLElement[]}
 */
export function socialButtons(socials) {
  const links = socialLinks(socials);
  if (links.length === 0) {
    return [];
  }
  const root = el('div', 'socials');
  for (const { network, href } of links) {
    const link = externalLink('social raised', href);
    link.append(icon(network), NETWORK_NAMES[network]);
    root.append(link);
  }
  return [root];
}

/**
 * @param {string} text
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
export function mapLink(text, strings) {
  return externalLink('map', mapsUrl(text), strings.map);
}

/**
 * @param {string} text
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
function address(text, strings) {
  const root = el('p', 'address');
  const line = el('span', undefined, `${text} · `);
  line.append(mapLink(text, strings));
  root.append(icon('pin'), line);

  return root;
}

/**
 * @param {Service[]} services
 * @param {string} currency
 * @param {Picks} picks
 * @param {Problem | null} problem
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
export function serviceStep(
  services,
  currency,
  picks,
  problem,
  locale,
  actions,
) {
  const root = el('section', 'card service-step');
  const rows = el('div', 'rows');
  const isCollapsed = picks.serviceId !== null && !picks.isPickingService;
  const shown = isCollapsed
    ? services.filter(({ id }) => id === picks.serviceId)
    : services;
  for (const service of shown) {
    const isPicked = service.id === picks.serviceId;
    const row = button(`row ${isPicked ? 'sel' : 'raised'}`, () =>
      actions.pickService(service.id),
    );
    row.setAttribute('aria-pressed', String(isPicked));
    row.append(
      el('span', 'emo', service.emoji ?? Array.from(initials(service.name))[0]),
      el('span', 'nm', service.name),
      el('span', 'pr', formatPrice(service.price, currency, locale.lang)),
    );
    rows.append(row);
  }
  const change = isCollapsed
    ? changeButton(actions.changeService, locale.strings)
    : undefined;
  root.append(
    stepTitle(1, picks.serviceId !== null, locale.strings.service, change),
    ...(problem === 'serviceGone'
      ? [el('p', 'problem', locale.strings.serviceGone)]
      : []),
    rows,
  );
  return root;
}

/**
 * @param {Extract<Offer, { status: 'open' }>} offer
 * @param {Picks} picks
 * @param {MonthNeighbours} neighbours
 * @param {Problem | null} problem
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
export function timeStep(
  offer,
  picks,
  neighbours,
  problem,
  locale,
  actions,
) {
  const { strings } = locale;
  const root = el('section', 'card time-step');
  const picked = offer.windows.find(({ id }) => id === picks.windowId);

  if (picked !== undefined && !picks.isPickingTime) {
    root.append(
      stepTitle(
        2,
        true,
        strings.dayAndTime,
        changeButton(actions.changeTime, strings),
      ),
      pickedTime(picked, locale, actions),
    );
    return root;
  }
  root.append(stepTitle(2, picked !== undefined, strings.dayAndTime));
  if (problem === 'taken' || problem === 'maybeBooked') {
    root.append(el('p', 'problem', strings[problem]));
  }

  if (picks.serviceId === null) {
    root.append(el('p', 'hint', strings.pickService));
  } else if (picks.month === null) {
    root.append(el('p', 'hint', strings.noWindows));
  } else {
    const slots = el('div', 'slots');
    const side = el('div', 'slot-times');
    side.append(
      el('div', 'divider'),
      timesPanel(offer.windows, picks, locale, actions),
    );
    slots.append(
      calendar(offer, picks.month, picks.date, neighbours, locale, actions),
      side,
    );
    root.append(slots);
  }
  return root;
}

/**
 * @param {Window} window
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
function pickedTime(window, { lang }, actions) {
  const row = button('row sel when', actions.changeTime);
  row.append(
    el('span', 'nm', dayTitle(window.date, lang)),
    el('span', 'pr', formatTime(window.time, lang)),
  );

  return row;
}

/**
 * @param {() => void} onClick
 * @param {Strings} strings
 * @returns {HTMLButtonElement}
 */
function changeButton(onClick, strings) {
  const root = button('change', onClick);
  root.textContent = strings.change;

  return root;
}

/**
 * @param {Extract<Offer, { status: 'open' }>} offer
 * @param {string} month
 * @param {string | null} pickedDate
 * @param {MonthNeighbours} neighbours
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
function calendar(offer, month, pickedDate, neighbours, locale, actions) {
  const root = el('div', 'calendar');
  const top = el('div', 'month');
  const arrows = el('div', 'arrows');
  arrows.append(
    arrow('back', locale.strings.prevMonth, neighbours.previous, actions),
    arrow('forward', locale.strings.nextMonth, neighbours.next, actions),
  );
  top.append(el('span', 'month-title', monthTitle(month, locale.lang)), arrows);

  const weekdays = el('div', 'grid');
  weekdays.append(
    ...weekdayNames(locale.lang).map((name) => el('span', 'wd', name)),
  );

  const openDates = new Set(offer.windows.map(({ date }) => date));
  const days = el('div', 'grid days');
  days.style.setProperty('--weeks', String(mostWeeks(offer)));
  for (const cell of monthCells(month, offer.today, openDates)) {
    days.append(cell === null ? el('span') : dayCell(cell, pickedDate, locale, actions));
  }

  root.append(top, weekdays, days);
  return root;
}

/**
 * @param {Extract<Offer, { status: 'open' }>} offer
 * @returns {number}
 */
function mostWeeks({ windows, today }) {
  const weeks = windowMonths(windows).map((month) =>
    Math.ceil(monthCells(month, today, new Set()).length / 7),
  );

  return Math.max(...weeks);
}

/**
 * @param {'back' | 'forward'} glyph
 * @param {string} label
 * @param {string | null} target
 * @param {Actions} actions
 * @returns {HTMLButtonElement}
 */
function arrow(glyph, label, target, actions) {
  const root = button('arrow raised', () => {
    if (target !== null) {
      actions.showMonth(target);
    }
  });
  root.disabled = target === null;
  root.setAttribute('aria-label', label);
  root.append(icon(glyph));

  return root;
}

/**
 * @param {import('./calendar.js').DayCell} cell
 * @param {string | null} pickedDate
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
function dayCell(cell, pickedDate, locale, actions) {
  const classes = ['day'];
  if (cell.isPast) classes.push('past');
  if (cell.isOpen) classes.push('open');
  if (cell.isToday) classes.push('today');
  if (cell.date === pickedDate) classes.push('sel');

  const root = cell.isOpen
    ? button(classes.join(' '), () => actions.pickDay(cell.date))
    : el('span', classes.join(' '));
  if (cell.isOpen) {
    root.setAttribute('aria-label', dayTitle(cell.date, locale.lang));
  }
  root.append(String(cell.day));

  return root;
}

/**
 * @param {Window[]} windows
 * @param {Picks} picks
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
function timesPanel(windows, picks, locale, actions) {
  const root = el('div', 'times-panel');
  root.append(
    picks.date === null
      ? el('p', 'hint', locale.strings.pickDay)
      : times(windows, picks.date, picks.windowId, locale, actions),
  );
  for (const date of new Set(windows.map((window) => window.date))) {
    const reserved = times(windows, date, null, locale, actions);
    reserved.classList.add('reserved');
    reserved.inert = true;
    root.append(reserved);
  }
  return root;
}

/**
 * @param {Window[]} windows
 * @param {string} date
 * @param {string | null} pickedId
 * @param {Locale} locale
 * @param {Actions} actions
 * @returns {HTMLElement}
 */
function times(windows, date, pickedId, locale, actions) {
  const { strings, lang } = locale;
  const root = el('div', 'times');
  root.append(
    el('p', 'times-title', `${strings.freeTime} ${dayTitle(date, lang)}`),
  );

  for (const { part, windows: partWindows } of dayParts(
    windows.filter((window) => window.date === date),
  )) {
    const group = el('div', 'part');
    const chips = el('div', 'chips');
    for (const window of partWindows) {
      const isPicked = window.id === pickedId;
      const chip = button(`chip ${isPicked ? 'sel' : 'raised'}`, () =>
        actions.pickWindow(window.id),
      );
      chip.setAttribute('aria-pressed', String(isPicked));
      chip.textContent = formatTime(window.time, lang);
      chips.append(chip);
    }
    group.append(el('p', 'lbl', strings[part]), chips);
    root.append(group);
  }
  return root;
}

/**
 * @param {string} title
 * @param {string} hint
 * @param {{ isFailure?: boolean, retry?: { label: string, action: () => void } }} [options]
 * @returns {HTMLElement}
 */
export function statusCard(title, hint, options = {}) {
  const root = el('section', 'card status');
  if (options.isFailure) {
    const glyph = el('span', 'status-icon');
    glyph.append(icon('offline'));
    root.append(glyph);
  }
  root.append(el('h2', 'status-title', title), el('p', 'hint', hint));
  if (options.retry) {
    const retry = button('cta', options.retry.action);
    retry.textContent = options.retry.label;
    root.append(retry);
  }
  return root;
}

/**
 * @param {Extract<Offer, { status: 'open' }>} offer
 * @param {Picks} picks
 * @param {Form} form
 * @param {Sending} sending
 * @param {Locale} locale
 * @param {() => void} onBook
 * @returns {HTMLElement}
 */
export function summaryCard(offer, picks, form, sending, locale, onBook) {
  const { strings, lang } = locale;
  const { service, window, missing: missingPick } = bookingSummary(offer, picks);
  const missing = missingPick ?? missingDetail(form);
  const root = el('aside', 'card summary');
  const when =
    window === null
      ? strings.notChosen
      : `${dayTitle(window.date, lang)}, ${formatTime(window.time, lang)}`;
  const book = button('cta', onBook);
  book.textContent = sending.isSending ? strings.booking : strings.book;
  book.disabled = missing !== null || sending.isSending;

  root.append(
    el('h2', 'h2', strings.yourBooking),
    summaryLine(strings.summaryService, service?.name ?? strings.notChosen),
    summaryLine(strings.summaryWhen, when),
  );
  if (service !== null) {
    const total = el('div', 'sum total');
    total.append(
      el('span', 'k', strings.summaryTotal),
      el('span', 'v', formatPrice(service.price, offer.currency, lang)),
    );
    root.append(total);
  }
  if (sending.problem !== null && sending.problem in SEND_PROBLEMS) {
    const key = SEND_PROBLEMS[/** @type {SendProblem} */ (sending.problem)];
    root.append(el('p', 'problem', strings[key]));
  }
  root.append(book);
  if (missing !== null) {
    root.append(el('p', 'hint center', strings[MISSING_HINTS[missing]]));
  }
  return root;
}

/**
 * @param {HTMLElement} trailing
 * @returns {HTMLElement}
 */
export function topBar(trailing) {
  const root = el('div', 'topbar');
  const bar = el('div', 'bar');
  bar.append(logoLink(), trailing);
  root.append(bar);

  return root;
}

/**
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
export function footer(strings) {
  const root = el('footer', 'footer');
  const bar = el('div', 'bar');
  const brand = el('div', 'brand');
  brand.append(logoLink(), el('span', undefined, strings.forMasters));
  const site = externalLink('site', SITE, new URL(SITE).host);
  site.append(icon('open'));
  bar.append(brand, site);
  root.append(bar);

  return root;
}

/** @returns {HTMLElement} */
function logoLink() {
  const link = externalLink('logo', SITE);
  const image = /** @type {HTMLImageElement} */ (el('img'));
  image.src = LOGO;
  image.alt = 'YOi';
  image.width = 44;
  image.height = 44;
  link.append(image);

  return link;
}

/**
 * @param {Locale} locale
 * @param {(lang: Language) => void} onChange
 * @returns {HTMLElement}
 */
export function languageMenu(locale, onChange) {
  const root = el('div', 'lang-menu');
  const select = /** @type {HTMLSelectElement} */ (el('select', 'lang'));
  select.setAttribute('aria-label', locale.strings.language);
  for (const [code, name] of Object.entries(LANGUAGE_NAMES)) {
    const option = /** @type {HTMLOptionElement} */ (el('option', undefined, name));
    option.value = code;
    option.selected = code === locale.lang;
    select.append(option);
  }
  select.addEventListener('change', () =>
    onChange(/** @type {Language} */ (select.value)),
  );
  root.append(select, icon('chevron'));

  return root;
}
